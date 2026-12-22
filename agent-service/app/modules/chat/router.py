from typing import Annotated

from fastapi import  APIRouter,Depends,Request,Header
from sqlalchemy.ext.asyncio.session import AsyncSession

from app import agent
from app.modules.chat.schema import ChatRequest
from app.modules.chat.service import ChatService
from app.infra.database import get_session
router=APIRouter(prefix="/api/v1/chat",tags=[])




def get_chat_service(
        http_request:Request,
        session:AsyncSession=Depends(get_session),
               ):
    agent=http_request.app.state.agent
    return ChatService(session,agent)

@router.post("")
async def chat(
        request:ChatRequest,
        user_id:Annotated[int,Header(alias="x-user-id")],
        service:ChatService=Depends(get_chat_service),
               ):

        async for event in service.chat_stream(user_id,request):
            yield event


