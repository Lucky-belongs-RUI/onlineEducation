# 在线教育平台（onlineEducation）

基于 **Spring Boot 3 + Vue 3 + FastAPI** 的在线教育平台，采用前后端分离架构，包含用户前台、管理后台和 AI 购课智能体服务。

## 界面预览

**用户前台首页**

![用户前台首页](docs/images/home.png)

**AI 购课助手**

![AI 购课助手](docs/images/ai-assistant.png)

## 功能概览

**用户前台**
- 首页轮播、课程浏览与分类筛选、课程详情、课程收藏
- 课程购买、支付、购买记录、课程文件下载
- 线上课程 + 线下课程
- 课程评论、论坛发帖 / 评论 / 点赞
- 新闻公告、关于我们
- 个人中心（资料、订单、收藏、论坛）
- AI 购课助手：多轮对话、历史会话管理

**管理后台**
- 用户管理、管理员管理
- 课程分类、课程信息、线下课程、课程文件管理
- 购买信息、评论、论坛、收藏、新闻公告管理
- 轮播图、关于我们、系统配置
- 登录 / 注册 / 修改密码 / 个人中心

**智能体服务**
- 基于 LangChain / LangGraph 的购课咨询智能体
- 课程推荐、RAG 检索（Milvus）、课件解析（MinerU）
- 会话持久化（PostgreSQL，不可用时自动降级为内存）

## 技术栈

| 模块 | 技术 |
|---|---|
| 后端 `backend` | Java 17、Spring Boot 3.4.1、MyBatis-Plus 3.5.9、MySQL、Maven |
| 前端 `frontend` | Vue 3.5、TypeScript、Vite 5、Element Plus、Pinia、Vue Router 4、Axios、Swiper、ECharts、Quill |
| 智能体 `agent-service` | Python 3.14+、FastAPI、LangChain / LangGraph、DeepSeek / DashScope、Milvus、PostgreSQL、uv |
| 数据库 | MySQL 5.7+ |

## 目录结构

```
onlineEducation-refactor/
├── backend/                    # Spring Boot 后端
│   ├── pom.xml
│   └── src/main/
│       ├── java/com/           # Controller / Service / DAO / Entity 等
│       └── resources/
│           ├── application.yml # 端口、数据源、MyBatis-Plus 配置
│           ├── mapper/         # MyBatis XML
│           └── static/upload/  # 上传文件目录
├── frontend/                   # 前端单工程（Vite 多页面）
│   ├── index.html              # 用户前台入口
│   ├── admin.html              # 管理后台入口
│   ├── vite.config.ts          # 端口与代理配置
│   └── src/
│       ├── front/              # 用户前台源码
│       └── admin/              # 管理后台源码
├── agent-service/              # AI 购课智能体（FastAPI）
│   ├── main.py
│   ├── pyproject.toml
│   ├── .env.example
│   └── app/                    # agent / modules / rag / infra 等
├── db/                         # 数据库脚本
│   ├── education.sql           # 基础初始化脚本
│   └── 2026-12-03-*.sql        # 后续增量脚本
├── docs/images/                # README 截图
└── .gitignore
```

## 环境要求

- JDK 17
- Maven 3.8+
- Node.js 18+
- MySQL 5.7+
- Python 3.14+ 与 [uv](https://github.com/astral-sh/uv)（仅 `agent-service` 需要）
- PostgreSQL（可选，用于会话持久化，未配置时自动降级为内存）
- Milvus（可选，用于 RAG 向量检索）

## 快速开始

### 1. 初始化数据库

```sql
CREATE DATABASE education DEFAULT CHARACTER SET utf8mb4;
```

```bash
mysql -uroot -p education < db/education.sql
```

`db/` 下的 `2026-12-03-*.sql` 为增量脚本，按需导入（如 AI 会话表、线下课程、课程封面、测试数据等）。

### 2. 启动后端

修改 `backend/src/main/resources/application.yml` 中的 MySQL 连接信息，然后：

```powershell
cd backend
mvn spring-boot:run
```

- 端口：`8080`
- 上下文路径：`/onlineEducation`
- 接口示例：`http://localhost:8080/onlineEducation/yonghu/list`

### 3. 启动前端

```powershell
cd frontend
npm install
npm run dev
```

- 用户前台：http://localhost:8082/
- 管理后台：http://localhost:8082/admin.html

`vite.config.ts` 中已配置开发代理：

| 前端路径前缀 | 转发目标 | 说明 |
|---|---|---|
| `/onlineEducation` | `http://localhost:8080` | Spring Boot 后端 |
| `/agent-api` | `http://127.0.0.1:8001` | AI 购课智能体 |

### 4. 启动智能体服务（可选）

```powershell
cd agent-service
Copy-Item .env.example .env
# 编辑 .env，填写数据库连接、模型 API Key 等
uv sync
uv run python main.py
```

- 默认端口：`8001`
- 健康检查：`http://localhost:8001/healthy`

主要环境变量：

| 变量 | 说明 |
|---|---|
| `APP_HOST` / `APP_PORT` | 服务监听地址与端口，默认 `0.0.0.0:8001` |
| `MYSQL_HOST` `MYSQL_PORT` `MYSQL_NAME` `MYSQL_USER` `MYSQL_PASSWORD` | 业务库 MySQL 连接 |
| `DB_HOST` `DB_PORT` `DB_NAME` `DB_USER` `DB_PASSWORD` | PostgreSQL 会话存储（可选） |
| `DEEPSEEK_API_KEY` | DeepSeek 模型密钥 |
| `DASHSCOPE_API_KEY` | DashScope 密钥（可选） |
| `MINERU_TOKEN` | MinerU 课件解析 Token（可选） |
| `MILVUS_HOST` / `MILVUS_PORT` | Milvus 连接（可选） |
| `CHAT_MODEL` | 对话模型名称 |
| `AGENT_FRONT_BASE_URL` | 前台地址，用于拼接课程详情链接 |

## 默认账号

| 角色 | 账号 | 密码 |
|---|---|---|
| 管理员 | `admin` | `admin` |
| 用户 | `账号1` | `123456` |

> 以上为初始测试数据，部署前请务必修改。

## 构建与部署

**前端打包**

```powershell
cd frontend
npm run build
```

产物位于 `frontend/dist/`，包含 `index.html`（前台）和 `admin.html`（后台）。

**后端打包**

```powershell
cd backend
mvn clean package -DskipTests
```

产物为 `target/` 下的可执行 jar。

**生产环境建议**

- 使用 Nginx 托管 `frontend/dist`，并反向代理：
  - `/onlineEducation/` → `http://127.0.0.1:8080`
  - `/agent-api/` → `http://127.0.0.1:8001`
- 后端与智能体仅监听 `127.0.0.1`，不直接暴露到公网。
- 全站启用 HTTPS。
- 数据库、模型 API Key 等敏感配置通过环境变量注入，不要提交到仓库。

## 安全注意事项

- `agent-service/.env`、`node_modules/`、`backend/target/`、`.venv/`、`.workbuddy/` 等已加入 `.gitignore`，请勿强制提交。
- 如密钥曾泄露，请及时在对应平台重新生成。
- 生产环境请修改默认管理员密码、数据库弱口令，并收紧文件上传接口权限与类型限制。
- 开源或公开分享前，请确认 `db/` 下的 SQL 不包含真实用户数据。