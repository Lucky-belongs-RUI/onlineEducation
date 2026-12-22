import logging

from langchain.chat_models import  init_chat_model
from app.core.config import  settings

from langchain.agents import create_agent
from app.core.logging import get_logger
from app.agent.tools import retrieve_insurance_clause,query_candidate_products
logger = get_logger(__name__)

SYSTEM_PROMPT = """
你是“安心保”的智能保险顾问。
你需要使用专业、准确、容易理解的语言回答用户的保险问题。
当信息不足时，应先向用户追问，不要编造保险产品或保障内容。
当用户询问保险条款问题时，必须调用工具查询条款，然后根据条款回答，不能自己编造。
"""



def init_insurance_agent(checkpointer):
    model=init_chat_model(
        model=settings.llm.chat_model,
        model_provider="deepseek",
        api_key=settings.llm.api_key,
        extra_body={"thinking":{"type":"disabled"}}
    )
    agent=create_agent(
        model=model,
        tools=[retrieve_insurance_clause,query_candidate_products],
        checkpointer=checkpointer,
        system_prompt=SYSTEM_PROMPT
    )
    logging.info("agent 创建成功")
    return agent

