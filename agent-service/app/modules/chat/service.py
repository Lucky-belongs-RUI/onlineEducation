from fastapi.sse import ServerSentEvent
from langchain.messages import HumanMessage
from langchain_core.messages import AIMessage
from langgraph.graph.state import CompiledStateGraph
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.logging import get_logger
from app.modules.chat_threads.repository import ChatThreadRepository
from app.modules.chat_threads.service import ChatThreadService
from .schema import ChatRequest

logger = get_logger(__name__)


def _delta_text(chunk) -> str | None:
    """从 v3 流式事件里取出增量文本"""
    if isinstance(chunk, AIMessage):
        return None
    if isinstance(chunk, dict):
        delta = chunk.get("delta") or {}
        if isinstance(delta, dict):
            return delta.get("text") or None
    return None


class ChatService:

    def __init__(self, session: AsyncSession, agent: CompiledStateGraph):
        self.agent = agent
        self.session = session
        self.repository = ChatThreadRepository(session)
        self.thread_service = ChatThreadService(session, agent)

    async def chat_stream(self, user_id: int, request: ChatRequest):
        """实现Agent流式对话的函数"""

        # 1.校验，判断当前thread_id是否属于当前用户
        chat_thread = await self.repository.required_owner(user_id, request.thread_id)
        if not chat_thread:
            # 流式响应一旦开始就无法再改状态码，这里用 error 事件把错误交给前端
            yield ServerSentEvent(data="会话不存在或不属于当前用户，请新建一个会话", event="error")
            return
        # 结束这次只读事务，避免流式输出期间一直占着连接
        await self.session.commit()

        # 2.组织消息与记忆配置
        _input = {"messages": [HumanMessage(request.message)]}
        config = {"configurable": {"thread_id": request.thread_id}}

        streamed = False
        fallback_text = ""

        try:
            # 3.调用Agent
            stream = await self.agent.astream_events(_input, config, version="v3")

            # 4.逐段吐出增量文本
            async for event in stream:
                if event.get("method") != "messages":
                    continue
                data = (event.get("params") or {}).get("data") or []
                if not data:
                    continue
                chunk = data[0]

                delta = _delta_text(chunk)
                if delta:
                    streamed = True
                    yield ServerSentEvent(data=delta, event="message")
                elif isinstance(chunk, AIMessage) and chunk.text:
                    # 完整消息先缓存，等流结束再决定是否兜底输出，避免和增量重复
                    fallback_text = chunk.text

            if not streamed and fallback_text:
                yield ServerSentEvent(data=fallback_text, event="message")

        except Exception as exc:  # noqa: BLE001 - 流式过程中出错要告诉前端
            logger.error(f"对话流式输出失败: {exc}")
            yield ServerSentEvent(data="抱歉，智能体暂时不可用，请稍后再试。", event="error")

        # 5.更新会话活跃时间，首轮对话自动命名
        try:
            await self.thread_service.touch(user_id, request.thread_id, request.message)
        except Exception as exc:  # noqa: BLE001 - 收尾失败不影响本次回答
            logger.warning(f"更新会话状态失败: {exc}")

        yield ServerSentEvent(data="END", event="done")
