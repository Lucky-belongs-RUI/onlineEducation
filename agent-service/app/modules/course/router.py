from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.infra.database import get_session
from .schemas import CourseCard, CourseCategories
from .service import CourseService

router = APIRouter(prefix="/api/v1/courses", tags=["课程目录（只读）"])


def get_course_service(session: AsyncSession = Depends(get_session)) -> CourseService:
    return CourseService(session)


@router.get("", response_model=list[CourseCard])
async def list_courses(
    keyword: str | None = Query(default=None, description="课程名 / 分类 / 简介关键词"),
    category: str | None = Query(default=None, description="课程分类"),
    mode: str | None = Query(default=None, description="online / offline"),
    max_price: int | None = Query(default=None, description="价格上限"),
    limit: int = Query(default=10, ge=1, le=50),
    service: CourseService = Depends(get_course_service),
) -> list[CourseCard]:
    """课程检索，供前端展示与联调使用"""
    return await service.list_courses(keyword, category, mode, max_price, limit)


@router.get("/categories", response_model=CourseCategories)
async def categories(service: CourseService = Depends(get_course_service)) -> CourseCategories:
    """线上 / 线下课程分类"""
    return await service.categories()


@router.get("/{source}/{course_id}", response_model=CourseCard)
async def get_course(
    source: str,
    course_id: int,
    service: CourseService = Depends(get_course_service),
) -> CourseCard:
    """课程详情，source 取 online / offline"""
    card = await service.get_course(source, course_id)
    if not card:
        raise HTTPException(status_code=404, detail="课程不存在")
    return card
