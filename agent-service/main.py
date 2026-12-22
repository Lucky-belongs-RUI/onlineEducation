import sys
from contextlib import asynccontextmanager

import uvicorn
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from starlette.responses import JSONResponse

from app.core.exceptions import ApplicationError
from app.core.logging import configure_logging, get_logger
from app.core.config import settings

configure_logging(settings.logging.level)

logger = get_logger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("课栈购课智能体启动中...")

    from app.infra.database import check_database, close_database
    from app.infra.checkpointer import init_checkpointer, close_checkpointer
    from app.agent.course_advisor import init_course_agent

    try:
        # 1.业务库（MySQL）必须可用，连不上直接启动失败，避免带病运行
        await check_database()

        # 2.会话状态存储（PostgreSQL），不可用时自动降级为内存
        checkpointer = await init_checkpointer()

        # 3.创建智能体并挂到 app.state，供各个路由复用
        app.state.agent = init_course_agent(checkpointer)

        yield

    finally:
        await close_database()
        await close_checkpointer()


app = FastAPI(
    title=settings.app.name,
    debug=settings.app.debug,
    lifespan=lifespan,
)

# 前端如果直连 8001 端口需要跨域；走 Vite/网关代理时同源，不受影响
app.add_middleware(
    CORSMiddleware,
    allow_origins=[o.strip() for o in settings.agent.cors_origins.split(",")],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(ApplicationError)
def handle_exception(request: Request, exc: ApplicationError):
    logger.error(f"处理异常, 请求路径: {request.url}, 异常信息: {exc}")
    return JSONResponse(
        status_code=exc.status_code,  # http状态码
        content={
            "code": exc.code,        # 错误码， error_code
            "message": exc.message     # 错误消息，error_message
        }
    )


from app.modules.course.router import router as course_api
from app.modules.chat_threads.router import router as chat_thread_api
from app.modules.chat.router import router as chat_api

app.include_router(course_api)
app.include_router(chat_thread_api)
app.include_router(chat_api)


@app.get("/healthy")
async def healthy() -> dict:
    """健康检查，前端用它判断智能体是否在线"""
    return {"status": "ok", "service": "course-agent"}


if __name__ == "__main__":
    logger.info(f"监听端口: {settings.app.port}")
    uvicorn.run("main:app",
                host=settings.app.host,
                port=settings.app.port,
                loop="asyncio:SelectorEventLoop" if sys.platform == "win32" else "auto",)
