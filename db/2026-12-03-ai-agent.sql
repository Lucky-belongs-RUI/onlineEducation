-- ============================================================
-- 购课智能体（Course Agent）建表脚本
-- 目标库：课栈业务库 education（MySQL 5.7）
-- 执行方式：
--   mysql -uroot -proot --default-character-set=utf8 education < db/2026-12-03-ai-agent.sql
--
-- 说明：
-- 1. 课程数据不落新表，Agent 直接只读 kechengxinxi / xianxiakecheng / kechengwenjian。
-- 2. 会话消息（LangGraph 状态快照）存在 PostgreSQL，由 checkpointer.setup() 自动建表，
--    这里只建会话清单表，用于左侧会话列表、重命名与删除。
-- 3. 本脚本可重复执行，不会影响已有数据。
-- ============================================================

CREATE TABLE IF NOT EXISTS `ai_chat_thread` (
  `id`         varchar(36)  NOT NULL                COMMENT '会话ID（UUID）',
  `user_id`    bigint(20)   NOT NULL                COMMENT '用户ID，对应 yonghu.id',
  `title`      varchar(200) NOT NULL DEFAULT '新会话' COMMENT '会话标题，首轮对话后自动生成',
  `created_at` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '最近活跃时间',
  PRIMARY KEY (`id`),
  KEY `idx_ai_thread_user` (`user_id`, `updated_at`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8 COMMENT = '购课智能体会话';

-- 手动验证：当前某用户的会话（把 1 换成实际 yonghu.id）
-- SELECT id, title, created_at, updated_at FROM ai_chat_thread WHERE user_id = 1 ORDER BY updated_at DESC;
