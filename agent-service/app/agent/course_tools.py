"""购课智能体的工具集

全部只读：查课、查详情、查分类、取当前日期。
下单仍然由用户在课程详情页完成，Agent 只负责把人送到正确的那一页。
"""

from datetime import datetime

from langchain.tools import tool

from app.infra.database import AsyncSessionFactory
from app.modules.course.service import CourseService


@tool
async def list_course_categories() -> dict:
    """列出平台当前所有课程分类。

    当用户还没说清想学什么方向，或者你不确定某个分类是否存在时，先调用它。
    返回线上课程分类与线下课程分类两组。
    """
    async with AsyncSessionFactory() as session:
        categories = await CourseService(session).categories()
        return {"线上课程分类": categories.online, "线下课程分类": categories.offline}


@tool
async def query_candidate_courses(
    keyword: str | None = None,
    category: str | None = None,
    mode: str | None = None,
    max_price: int | None = None,
    limit: int = 5,
) -> list[dict]:
    """按条件检索候选课程，返回课程卡片列表（含价格、简介、名额、上课时间、详情页链接）。

    只要用户问到"有什么课""推荐一下""多少钱""什么时候上课""还有名额吗"，
    都必须先调用本工具，不要凭记忆回答。

    Args:
        keyword: 关键词，会匹配课程名 / 分类 / 简介 / 上课地址，例如 "Vue"、"数据分析"、"杭州"。
        category: 课程分类，取值必须来自 list_course_categories 的返回结果。
        mode: 上课形式，可选 online（线上）或 offline（线下）；不传表示两者都查。
        max_price: 价格上限（元），只返回价格小于等于该值的课程。
        limit: 最多返回几门课，默认 5，最大 10。
    """
    async with AsyncSessionFactory() as session:
        cards = await CourseService(session).list_courses(
            keyword=keyword,
            category=category,
            mode=mode,
            max_price=max_price,
            limit=limit,
        )
        return [card.brief() for card in cards]


@tool
async def get_course_detail(course_id: int, source: str = "online") -> dict:
    """查询单门课程的完整信息，包含简介、价格、课件清单，以及线下课的上课时间、地址与剩余名额。

    当用户已经锁定某门课、追问细节时使用。course_id 与 source 必须来自 query_candidate_courses 的返回结果。

    Args:
        course_id: 课程编号。
        source: 课程来源，online 表示线上课，offline 表示线下课。
    """
    async with AsyncSessionFactory() as session:
        service = CourseService(session)
        card = await service.get_course(source, course_id)
        if not card:
            return {"error": "课程不存在，请重新检索"}
        data = card.brief()
        data["intro"] = card.intro
        data["courseware"] = await service.courseware(card.name, 5)
        return data


@tool
def get_today() -> str:
    """获取服务器当前日期与星期，用于判断线下课是否已开课、课程是否近期开课。"""
    now = datetime.now()
    weekday = "一二三四五六日"[now.weekday()]
    return now.strftime(f"%Y-%m-%d 星期{weekday} %H:%M")
