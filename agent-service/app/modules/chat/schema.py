from pydantic import Field

from app.common.schemas import BaseSchema


class ChatRequest(BaseSchema):
    # 会话ID在库里是 varchar(36)，这里保持字符串原样透传，
    # 避免 UUID 类型被驱动转成无横线的 hex，导致查不到会话
    thread_id: str = Field(min_length=1)
    message: str = Field(min_length=1)
