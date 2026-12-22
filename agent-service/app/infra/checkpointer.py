import asyncio
import sys

from langgraph.checkpoint.postgres.aio import AsyncPostgresSaver
from psycopg.rows import dict_row
from psycopg_pool import AsyncConnectionPool

from app.core.config import settings
from app.core.logging import get_logger

logger = get_logger(__name__)

# 1.创建checkpointer专用连接池（PostgreSQL 只存对话状态快照）
checkpoint_pool = AsyncConnectionPool(
    conninfo=settings.db.checkpoint_url,
    min_size=1,  # 池最小连接数
    max_size=5,  # 池最大连接数
    kwargs={
        "autocommit": True,       # 自动提交事务
        "prepare_threshold": 0,   # 不做预准备sql
        "row_factory": dict_row,  # 查询结果以dict返回
    },
    open=False,  # 不自动创建连接
    timeout=5,   # 建连超时，避免启动阶段长时间卡住
)


async def init_checkpointer():
    """初始化checkpointer

    PostgreSQL 可用时用 AsyncPostgresSaver 持久化会话状态；
    不可用时降级为内存存储，保证服务仍能启动（进程重启后历史消息会丢失）。
    """

    # psycopg 异步模式不支持 Windows 的 ProactorEventLoop，
    # 本地用 python main.py 启动时会切换成 SelectorEventLoop；Docker(Linux) 不受影响。
    loop = asyncio.get_running_loop()
    if sys.platform == "win32" and type(loop).__name__ == "ProactorEventLoop":
        logger.warning("当前为 Windows ProactorEventLoop，psycopg 无法使用；本次改用内存会话存储")
        from langgraph.checkpoint.memory import InMemorySaver

        return InMemorySaver()

    try:
        await checkpoint_pool.open(wait=False)   # 初始化连接（不阻塞等待）
        await checkpoint_pool.wait(timeout=5)    # 最多等 5 秒
        checkpointer = AsyncPostgresSaver(checkpoint_pool)
        await checkpointer.setup()               # 自动创建 checkpoints 相关表
        logger.info("Checkpointer(PostgreSQL) 初始化成功~✅️")
        return checkpointer
    except Exception as exc:  # noqa: BLE001 - 启动阶段需要兜底而不是直接崩掉
        logger.warning(f"PostgreSQL 不可用，降级为内存会话存储：{exc}")
        from langgraph.checkpoint.memory import InMemorySaver

        return InMemorySaver()


# 3.关闭连接
async def close_checkpointer() -> None:
    """关闭Checkpointer连接池"""
    try:
        await checkpoint_pool.close()
        logger.info("Checkpointer连接池已关闭")
    except Exception:  # noqa: BLE001 - 未成功打开时忽略
        pass
