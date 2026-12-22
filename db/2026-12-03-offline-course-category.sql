-- 线下课程分类表（与线上课程分类 kechengfenlei 相互独立，可通过接口同步线上分类）
-- 执行：mysql -uroot -proot --default-character-set=utf8 education < db/2026-12-03-offline-course-category.sql

CREATE TABLE IF NOT EXISTS `xianxiakechengfenlei` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键',
  `addtime` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `kechengfenlei` varchar(200) NOT NULL COMMENT '线下课程分类',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_xianxiakechengfenlei` (`kechengfenlei`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='线下课程分类';

-- 初始化：把线下课程里已经用到的分类补进来，保证历史数据不丢分类入口
INSERT INTO `xianxiakechengfenlei` (`kechengfenlei`)
SELECT DISTINCT t.`kechengfenlei`
FROM `xianxiakecheng` t
WHERE t.`kechengfenlei` IS NOT NULL
  AND t.`kechengfenlei` <> ''
  AND NOT EXISTS (SELECT 1 FROM `xianxiakechengfenlei` f WHERE f.`kechengfenlei` = t.`kechengfenlei`);
