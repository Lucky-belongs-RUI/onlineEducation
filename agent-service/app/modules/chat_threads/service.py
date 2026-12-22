from datetime import datetime

from langchain_core.messages import HumanMessage, AIMessage
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from .exceptions import ChatThreadNotFound
from .repository import ChatThreadRepository
from .models import ChatThread
from .schemas import ChatHistoryResponse, ChatMessageResponse


class ChatThreadService:

    def __init__(self, session: AsyncSession, agent):
        self.session = session
        self.agent = agent
        self.repository = ChatThreadRepository(session)

    async def add(self, user_id: int, title: str) -> ChatThread:
        # 用上下文管理，开启事务，运行完成，自动commit，出现异常，自动rollback
        async with self.session.begin():
            chat_thread = ChatThread(user_id=user_id, title=title or settings.agent.default_title)
            await self.repository.add(chat_thread)
            # 时间戳由数据库默认值生成，必须回读一次，否则响应序列化取不到 created_at / updated_at
            await self.session.flush()
            await self.session.refresh(chat_thread)
        return chat_thread

    async def list_by_user(self, user_id: int):
        return await self.repository.list_by_user_id(user_id)

    async def remove(self, user_id: int, id: str):
        async with self.session.begin():
            # 1.查询会话，校验会话是否属于当前用户
            chat_thread = await self.repository.required_owner(user_id, id)
            if not chat_thread:
                raise ChatThreadNotFound()
            # 2.删除会话的历史消息（State的所有的快照）
            await self.agent.checkpointer.adelete_thread(id)
            # 3.删除会话
            await self.repository.delete(chat_thread)

    async def rename(self, user_id: int, id: str, title: str):
        async with self.session.begin():
            chat_thread = await self.repository.required_owner(user_id, id)
            if not chat_thread:
                raise ChatThreadNotFound()
            chat_thread.title = title
            await self.session.flush()
            await self.session.refresh(chat_thread)
            return chat_thread

    async def get_chat_history(self, user_id: int, thread_id: str) -> ChatHistoryResponse:
        # 1.校验当前会话是否属于当前用户
        chat_thread = await self.repository.required_owner(user_id, thread_id)
        if not chat_thread:
            raise ChatThreadNotFound()

        # 2.查询会话历史（LangGraph 状态快照）
        config = {"configurable": {"thread_id": thread_id}}
        state_snapshot = await self.agent.aget_state(config)

        # 3.封装历史消息
        messages: list[ChatMessageResponse] = []
        for message in state_snapshot.values.get("messages", []):
            if isinstance(message, HumanMessage):
                role = "user"
            elif isinstance(message, AIMessage):
                role = "assistant"
            else:
                continue
            if message.text:
                messages.append(ChatMessageResponse(role=role, content=message.text))

        return ChatHistoryResponse(thread_id=thread_id, messages=messages)

    async def touch(self, user_id: int, thread_id: str, first_message: str | None = None):
        """对话结束后更新活跃时间；标题还是默认值时，用首条消息自动命名"""
        values = {"updated_at": datetime.now()}
        thread = await self.repository.required_owner(user_id, thread_id)
        if not thread:
            return
        if first_message and (not thread.title or thread.title in ("新会话", settings.agent.default_title)):
            title = " ".join(first_message.split())
            if len(title) > settings.agent.title_max_len:
                title = title[: settings.agent.title_max_len] + "…"
            values["title"] = title

        await self.session.execute(
            update(ChatThread).where(ChatThread.id == thread_id).values(**values)
        )
        await self.session.commit()
