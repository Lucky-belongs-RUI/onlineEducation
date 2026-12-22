from pathlib import Path
from urllib.parse import quote_plus

from pydantic import Field, computed_field, PostgresDsn
from pydantic_settings import BaseSettings, SettingsConfigDict

# 以当前文件为基准，找向上2级的父目录，也就是项目的根目录
APP_ROOT = Path(__file__).resolve().parents[2]


class EnvSettings(BaseSettings):
    """公共settings，配置.env文件位置"""
    model_config = SettingsConfigDict(
        env_file=(APP_ROOT / ".env",),
        env_file_encoding="utf-8",
        extra="ignore",  # settings中未定义的字段被忽略
    )


class AppSettings(EnvSettings):
    """应用相关设置"""
    name: str = Field(alias="APP_NAME")
    host: str = Field(alias="APP_HOST", default="127.0.0.1")
    port: int = Field(alias="APP_PORT", default=8001)
    debug: bool = Field(alias="APP_DEBUG", default=True, description="是否开启FastAPI的DEBUG模式")


class MysqlSettings(EnvSettings):
    """业务库（课栈 MySQL）相关设置

    课程、课件、订单都在课栈的 MySQL 里，Agent 直接只读查询，
    不再维护一份课程镜像，避免数据漂移。
    """
    host: str = Field(alias="MYSQL_HOST", default="127.0.0.1")
    port: int = Field(alias="MYSQL_PORT", default=3306)
    name: str = Field(alias="MYSQL_NAME", default="education")
    user: str = Field(alias="MYSQL_USER", default="root")
    password: str = Field(alias="MYSQL_PASSWORD", default="root")
    echo: bool = Field(alias="MYSQL_ECHO", default=False)
    pool_size: int = Field(alias="MYSQL_POOL_SIZE", default=5)
    max_overflow: int = Field(alias="MYSQL_MAX_OVERFLOW", default=10)
    pool_timeout: int = Field(alias="MYSQL_POOL_TIMEOUT", default=30)
    pool_recycle: int = Field(alias="MYSQL_POOL_RECYCLE", default=1800)

    @computed_field
    @property
    def url(self) -> str:
        return (
            f"mysql+aiomysql://{quote_plus(self.user)}:{quote_plus(self.password)}"
            f"@{self.host}:{self.port}/{self.name}?charset=utf8mb4"
        )


class DatabaseSettings(EnvSettings):
    """LangGraph checkpointer 专用库（PostgreSQL）

    只用于存对话状态快照，业务数据一律走 MySQL。
    """
    host: str = Field(alias="DB_HOST", default="localhost")
    port: int = Field(alias="DB_PORT", default=5432)
    name: str = Field(alias="DB_NAME", default="insurance")
    user: str = Field(alias="DB_USER", default="insurance")
    password: str = Field(alias="DB_PASSWORD", default="insurance123")
    echo: bool = Field(alias="DB_ECHO", default=False)
    pool_size: int = Field(alias="DB_POOL_SIZE", default=5)
    max_overflow: int = Field(alias="DB_MAX_OVERFLOW", default=10)
    pool_timeout: int = Field(alias="DB_POOL_TIMEOUT", default=30)
    pool_recycle: int = Field(alias="DB_POOL_RECYCLE", default=1800)

    def build_url(self, scheme: str):
        # 自动拼接URL路径
        return PostgresDsn.build(
            scheme=scheme,
            host=self.host,
            port=self.port,
            username=self.user,
            password=self.password
        ).encoded_string()

    @computed_field
    @property
    def url(self) -> str:
        # 自动拼接URL路径
        return self.build_url("postgresql+asyncpg")

    @computed_field
    @property
    def checkpoint_url(self) -> str:
        # 自动拼接URL路径
        return self.build_url("postgresql")


class LLMSettings(EnvSettings):
    """模型相关配置"""
    api_key: str = Field(alias="DEEPSEEK_API_KEY")
    chat_model: str = Field(alias="CHAT_MODEL", default="deepseek-v4-flash")
    dashscope_api_key: str = Field(alias="DASHSCOPE_API_KEY", default="")
    dashscope_base_url: str = Field(alias="DASHSCOPE_BASE_URL", default="")


class LoggingSettings(EnvSettings):
    """日志相关配置"""
    level: str = Field(alias="LOGGING_LEVEL", default="INFO")


class AgentSettings(EnvSettings):
    """智能体行为配置"""
    default_title: str = Field(alias="AGENT_DEFAULT_TITLE", default="新会话")
    title_max_len: int = Field(alias="AGENT_TITLE_MAX_LEN", default=20)
    cors_origins: str = Field(alias="AGENT_CORS_ORIGINS", default="*")
    # 前端站点地址，用于拼课程详情链接
    front_base_url: str = Field(alias="AGENT_FRONT_BASE_URL", default="http://localhost:8082/index.html")


class RAGSettings(EnvSettings):
    """RAG相关配置（当前未启用向量检索，保留配置位以便后续接入 Milvus）"""
    mineru_token: str = Field(alias="MINERU_TOKEN", default="")
    milvus_host: str = Field(alias="MILVUS_HOST", default="127.0.0.1")
    milvus_port: int = Field(alias="MILVUS_PORT", default=19530)

    @computed_field
    @property
    def milvus_url(self) -> str:
        return f"http://{self.milvus_host}:{self.milvus_port}"


class Settings(BaseSettings):
    app: AppSettings = Field(default_factory=AppSettings)
    mysql: MysqlSettings = Field(default_factory=MysqlSettings)
    db: DatabaseSettings = Field(default_factory=DatabaseSettings)
    llm: LLMSettings = Field(default_factory=LLMSettings)
    logging: LoggingSettings = Field(default_factory=LoggingSettings)
    agent: AgentSettings = Field(default_factory=AgentSettings)
    rag: RAGSettings = Field(default_factory=RAGSettings)


# 项目启动直接初始化
settings = Settings()
