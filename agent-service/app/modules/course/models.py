"""课程相关的只读数据模型

直接映射课栈现有的 MySQL 表，Agent 不持有课程写入权限，
课程的新增/修改仍然只发生管理端，避免两边数据打架。
"""

from datetime import date, datetime

from sqlalchemy import BigInteger, Date, DateTime, Integer, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from app.common.models import Base


class Kechengxinxi(Base):
    """线上课程（原表 kechengxinxi）"""

    __tablename__ = "kechengxinxi"

    id: Mapped[int] = mapped_column(BigInteger, primary_key=True)
    addtime: Mapped[datetime | None] = mapped_column(DateTime, server_default=func.now())
    kechengmingcheng: Mapped[str] = mapped_column(String(200))
    kechengfenlei: Mapped[str] = mapped_column(String(200))
    kechengtupian: Mapped[str | None] = mapped_column(Text)
    shipinjieshao: Mapped[str | None] = mapped_column(Text)
    kechengjiage: Mapped[int | None] = mapped_column(Integer)
    kechengjianjie: Mapped[str | None] = mapped_column(Text)
    faburiqi: Mapped[date | None] = mapped_column(Date)
    storeupnum: Mapped[int | None] = mapped_column(Integer, default=0)


class Xianxiakecheng(Base):
    """线下课程（原表 xianxiakecheng）"""

    __tablename__ = "xianxiakecheng"

    id: Mapped[int] = mapped_column(BigInteger, primary_key=True)
    addtime: Mapped[datetime | None] = mapped_column(DateTime, server_default=func.now())
    kechengmingcheng: Mapped[str] = mapped_column(String(200))
    kechengfenlei: Mapped[str | None] = mapped_column(String(200))
    kechengtupian: Mapped[str | None] = mapped_column(Text)
    kechengjiage: Mapped[int | None] = mapped_column(Integer, default=0)
    kucun: Mapped[int] = mapped_column(Integer, default=0)
    shangkeshijian: Mapped[datetime] = mapped_column(DateTime)
    shangkedizhi: Mapped[str | None] = mapped_column(String(255))
    kechengjianjie: Mapped[str | None] = mapped_column(Text)
    faburiqi: Mapped[date | None] = mapped_column(Date)
    storeupnum: Mapped[int | None] = mapped_column(Integer, default=0)


class Kechengwenjian(Base):
    """课程课件（原表 kechengwenjian）"""

    __tablename__ = "kechengwenjian"

    id: Mapped[int] = mapped_column(BigInteger, primary_key=True)
    kechengmingcheng: Mapped[str | None] = mapped_column(String(200))
    kechengfenlei: Mapped[str | None] = mapped_column(String(200))
    wenjianxinxi: Mapped[str | None] = mapped_column(Text)
    xinxibeizhu: Mapped[str | None] = mapped_column(String(200))
