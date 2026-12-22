from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.product.repository import ProductRepository


class ProductService():
    def __init__(self,session:AsyncSession):
        self.session=session
        self.repository=ProductRepository(session)

    def list_products(self,category:str | None =None):
        return self.repository.query_by_category(category)
