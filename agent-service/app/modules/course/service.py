from datetime import datetime

from sqlalchemy.ext.asyncio import AsyncSession

from .models import Kechengxinxi, Xianxiakecheng
from .repository import CourseRepository
from .schemas import CourseCard, CourseCategories

ONLINE_DETAIL_PATH = "/index/kechengxinxiDetail"
OFFLINE_DETAIL_PATH = "/index/xianxiakechengDetail"

_MODE_ALIASES = {
    "online": "online",
    "线上": "online",
    "线上课": "online",
    "录播": "online",
    "offline": "offline",
    "线下": "offline",
    "线下课": "offline",
    "面授": "offline",
}


def _normalize_mode(mode: str | None) -> str | None:
    if not mode:
        return None
    return _MODE_ALIASES.get(str(mode).strip().lower()) or _MODE_ALIASES.get(str(mode).strip())


class CourseService:
    def __init__(self, session: AsyncSession):
        self.session = session
        self.repository = CourseRepository(session)

    # ---------- 对外能力 ----------
    async def list_courses(
        self,
        keyword: str | None = None,
        category: str | None = None,
        mode: str | None = None,
        max_price: int | None = None,
        limit: int = 5,
    ) -> list[CourseCard]:
        """按条件筛选候选课程，线上 + 线下合并返回"""
        mode = _normalize_mode(mode)
        limit = max(1, min(int(limit or 5), 10))

        online_rows: list[Kechengxinxi] = []
        offline_rows: list[Xianxiakecheng] = []

        if mode in (None, "online"):
            online_rows = await self.repository.search_online(keyword, category, max_price, limit)
        if mode in (None, "offline"):
            offline_rows = await self.repository.search_offline(keyword, category, max_price, limit)

        counts = await self._courseware_counts(
            [r.kechengmingcheng for r in online_rows] + [r.kechengmingcheng for r in offline_rows]
        )

        cards = [self._online_card(r, counts) for r in online_rows]
        cards += [self._offline_card(r, counts) for r in offline_rows]

        # 可售优先，其次按价格升序
        cards.sort(key=lambda c: (not c.available, c.price))
        return cards[:limit]

    async def get_course(self, source: str, course_id: int) -> CourseCard | None:
        source = _normalize_mode(source) or "online"
        if source == "offline":
            row = await self.repository.get_offline(course_id)
            if not row:
                return None
            counts = await self._courseware_counts([row.kechengmingcheng])
            card = self._offline_card(row, counts)
        else:
            row = await self.repository.get_online(course_id)
            if not row:
                return None
            counts = await self._courseware_counts([row.kechengmingcheng])
            card = self._online_card(row, counts)
        return card

    async def find_by_name(self, name: str) -> list[CourseCard]:
        """用户说「那门 Vue 的课」时，用名字反查课程"""
        online, offline = await self.repository.find_by_name(name)
        rows = [r for r in (online, offline) if r]
        if not rows:
            return []
        counts = await self._courseware_counts([r.kechengmingcheng for r in rows])
        cards = [
            self._offline_card(r, counts) if isinstance(r, Xianxiakecheng) else self._online_card(r, counts)
            for r in rows
        ]
        return cards

    async def categories(self) -> CourseCategories:
        return CourseCategories(
            online=await self.repository.online_categories(),
            offline=await self.repository.offline_categories(),
        )

    async def courseware(self, name: str, limit: int = 5) -> list[str]:
        rows = await self.repository.courseware_of(name, limit)
        return [r.xinxibeizhu or (r.wenjianxinxi or "").split("/")[-1] for r in rows]

    # ---------- 内部转换 ----------
    async def _courseware_counts(self, names: list[str]) -> dict[str, int]:
        return await self.repository.courseware_counts([n for n in names if n])

    def _online_card(self, row: Kechengxinxi, counts: dict[str, int]) -> CourseCard:
        return CourseCard(
            source="online",
            id=row.id,
            name=row.kechengmingcheng,
            category=row.kechengfenlei,
            mode="线上",
            price=int(row.kechengjiage or 0),
            intro=row.kechengjianjie,
            cover=row.kechengtupian,
            publish_date=row.faburiqi,
            storeup=int(row.storeupnum or 0),
            courseware_count=counts.get(row.kechengmingcheng, 0),
            available=True,
            url=f"{ONLINE_DETAIL_PATH}?id={row.id}",
        )

    def _offline_card(self, row: Xianxiakecheng, counts: dict[str, int]) -> CourseCard:
        available = True
        reason = None
        if row.shangkeshijian and row.shangkeshijian <= datetime.now():
            available = False
            reason = "课程已开课，停止报名"
        elif int(row.kucun or 0) <= 0:
            available = False
            reason = "名额已售罄"

        return CourseCard(
            source="offline",
            id=row.id,
            name=row.kechengmingcheng,
            category=row.kechengfenlei,
            mode="线下",
            price=int(row.kechengjiage or 0),
            intro=row.kechengjianjie,
            cover=row.kechengtupian,
            publish_date=row.faburiqi,
            storeup=int(row.storeupnum or 0),
            courseware_count=counts.get(row.kechengmingcheng, 0),
            stock=int(row.kucun or 0),
            class_time=row.shangkeshijian,
            address=row.shangkedizhi,
            available=available,
            unavailable_reason=reason,
            url=f"{OFFLINE_DETAIL_PATH}?id={row.id}",
        )
