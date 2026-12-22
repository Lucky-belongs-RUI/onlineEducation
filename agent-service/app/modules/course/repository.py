from decimal import Decimal

from sqlalchemy import func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from .models import Kechengwenjian, Kechengxinxi, Xianxiakecheng


class CourseRepository:
    """课程只读仓储：线上 / 线下两张表统一出口"""

    def __init__(self, session: AsyncSession):
        self.session = session

    # ---------- 列表查询 ----------
    async def search_online(
        self,
        keyword: str | None = None,
        category: str | None = None,
        max_price: Decimal | None = None,
        limit: int = 5,
    ) -> list[Kechengxinxi]:
        conditions = []
        if keyword:
            like = f"%{keyword}%"
            conditions.append(
                or_(
                    Kechengxinxi.kechengmingcheng.like(like),
                    Kechengxinxi.kechengfenlei.like(like),
                    Kechengxinxi.kechengjianjie.like(like),
                )
            )
        if category:
            conditions.append(Kechengxinxi.kechengfenlei == category)
        if max_price is not None:
            conditions.append(Kechengxinxi.kechengjiage <= max_price)

        rows = await self.session.scalars(
            select(Kechengxinxi)
            .where(*conditions)
            .order_by(Kechengxinxi.kechengjiage.asc(), Kechengxinxi.id.asc())
            .limit(limit)
        )
        return list(rows.all())

    async def search_offline(
        self,
        keyword: str | None = None,
        category: str | None = None,
        max_price: Decimal | None = None,
        limit: int = 5,
    ) -> list[Xianxiakecheng]:
        conditions = []
        if keyword:
            like = f"%{keyword}%"
            conditions.append(
                or_(
                    Xianxiakecheng.kechengmingcheng.like(like),
                    Xianxiakecheng.kechengfenlei.like(like),
                    Xianxiakecheng.kechengjianjie.like(like),
                    Xianxiakecheng.shangkedizhi.like(like),
                )
            )
        if category:
            conditions.append(Xianxiakecheng.kechengfenlei == category)
        if max_price is not None:
            conditions.append(Xianxiakecheng.kechengjiage <= max_price)

        rows = await self.session.scalars(
            select(Xianxiakecheng)
            .where(*conditions)
            .order_by(Xianxiakecheng.shangkeshijian.asc(), Xianxiakecheng.id.asc())
            .limit(limit)
        )
        return list(rows.all())

    # ---------- 单条查询 ----------
    async def get_online(self, course_id: int) -> Kechengxinxi | None:
        return await self.session.scalar(
            select(Kechengxinxi).where(Kechengxinxi.id == course_id)
        )

    async def get_offline(self, course_id: int) -> Xianxiakecheng | None:
        return await self.session.scalar(
            select(Xianxiakecheng).where(Xianxiakecheng.id == course_id)
        )

    async def find_by_name(self, name: str) -> tuple[Kechengxinxi | None, Xianxiakecheng | None]:
        """按课程名精确/模糊匹配，供「那门课多少钱」这类指代使用"""
        online = await self.session.scalar(
            select(Kechengxinxi).where(Kechengxinxi.kechengmingcheng.like(f"%{name}%")).limit(1)
        )
        offline = await self.session.scalar(
            select(Xianxiakecheng).where(Xianxiakecheng.kechengmingcheng.like(f"%{name}%")).limit(1)
        )
        return online, offline

    # ---------- 分类 ----------
    async def online_categories(self) -> list[str]:
        rows = await self.session.scalars(
            select(Kechengxinxi.kechengfenlei).distinct().order_by(Kechengxinxi.kechengfenlei.asc())
        )
        return [r for r in rows.all() if r]

    async def offline_categories(self) -> list[str]:
        rows = await self.session.scalars(
            select(Xianxiakecheng.kechengfenlei).distinct().order_by(Xianxiakecheng.kechengfenlei.asc())
        )
        return [r for r in rows.all() if r]

    # ---------- 课件 ----------
    async def courseware_counts(self, names: list[str]) -> dict[str, int]:
        if not names:
            return {}
        rows = await self.session.execute(
            select(Kechengwenjian.kechengmingcheng, func.count(Kechengwenjian.id))
            .where(Kechengwenjian.kechengmingcheng.in_(names))
            .group_by(Kechengwenjian.kechengmingcheng)
        )
        return {name: int(count) for name, count in rows.all() if name}

    async def courseware_of(self, name: str, limit: int = 5) -> list[Kechengwenjian]:
        rows = await self.session.scalars(
            select(Kechengwenjian)
            .where(Kechengwenjian.kechengmingcheng == name)
            .order_by(Kechengwenjian.id.asc())
            .limit(limit)
        )
        return list(rows.all())
