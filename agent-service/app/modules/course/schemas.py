from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel


class CourseCard(BaseModel):
    """给智能体 / 前端使用的课程卡片"""

    source: Literal["online", "offline"]
    id: int
    name: str
    category: str | None = None
    mode: Literal["线上", "线下"] = "线上"
    price: int = 0
    intro: str | None = None
    cover: str | None = None
    publish_date: date | None = None
    storeup: int = 0
    courseware_count: int = 0
    # 仅线下课程有值
    stock: int | None = None
    class_time: datetime | None = None
    address: str | None = None
    available: bool = True
    unavailable_reason: str | None = None
    # 前端 hash 路由，模型输出成 Markdown 链接即可点击
    url: str = ""

    def brief(self) -> dict:
        """精简视图：控制 token 消耗，只把模型决策需要的字段给它"""
        data = {
            "course_id": self.id,
            "source": self.source,
            "name": self.name,
            "category": self.category,
            "mode": self.mode,
            "price": self.price,
            "intro": self.intro,
            "publish_date": self.publish_date.isoformat() if self.publish_date else None,
            "courseware_count": self.courseware_count,
            "available": self.available,
            "url": self.url,
        }
        if self.source == "offline":
            data["class_time"] = self.class_time.strftime("%Y-%m-%d %H:%M") if self.class_time else None
            data["address"] = self.address
            data["stock"] = self.stock
            if self.unavailable_reason:
                data["unavailable_reason"] = self.unavailable_reason
        return data


class CourseCategories(BaseModel):
    online: list[str] = []
    offline: list[str] = []
