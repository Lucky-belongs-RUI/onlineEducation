-- ============================================================
-- 线下课程（含库存、上课时间、上课地址）迁移脚本
-- 适用：MySQL 5.7 / 库 education
-- ============================================================

CREATE TABLE IF NOT EXISTS `xianxiakecheng` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键',
  `addtime` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `kechengmingcheng` varchar(200) NOT NULL COMMENT '课程名称',
  `kechengfenlei` varchar(200) DEFAULT NULL COMMENT '课程分类',
  `kechengtupian` longtext COMMENT '课程图片',
  `kechengjiage` int(11) DEFAULT 0 COMMENT '课程价格',
  `kucun` int(11) NOT NULL DEFAULT 0 COMMENT '剩余库存（购买后 -1）',
  `shangkeshijian` datetime NOT NULL COMMENT '上课时间（到点后不可购买）',
  `shangkedizhi` varchar(255) DEFAULT NULL COMMENT '上课地址',
  `kechengjianjie` longtext COMMENT '课程描述',
  `faburiqi` date DEFAULT NULL COMMENT '发布日期',
  `storeupnum` int(11) DEFAULT 0 COMMENT '收藏数',
  PRIMARY KEY (`id`),
  KEY `idx_shangkeshijian` (`shangkeshijian`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='线下课程';

-- 订单表增加来源表标识，区分线上课程与线下课程
ALTER TABLE `goumaixinxi`
  ADD COLUMN `crosstable` varchar(50) DEFAULT 'kechengxinxi' COMMENT '来源表：kechengxinxi 线上课程 / xianxiakecheng 线下课程' AFTER `crossrefid`;

UPDATE `goumaixinxi` SET `crosstable` = 'kechengxinxi' WHERE `crosstable` IS NULL;

-- 演示数据：2 场可售 + 1 场已过期
INSERT INTO `xianxiakecheng`
  (`kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `kechengjiage`, `kucun`, `shangkeshijian`, `shangkedizhi`, `kechengjianjie`, `faburiqi`)
SELECT '线下集训营 · 面授班第一期', '面授集训', 'upload/kechengxinxi_kechengtupian1.jpg', 1280, 12,
       DATE_ADD(NOW(), INTERVAL 12 DAY), '杭州市西湖区文三路 100 号 教学楼 3F-302',
       '小班面授，12 人满班。课程描述：报到当天请携带身份证，上课地址为杭州市西湖区文三路 100 号教学楼 3F-302，地铁 2 号线学院路站 B 口步行 300 米。', DATE(NOW())
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `xianxiakecheng` WHERE `kechengmingcheng` = '线下集训营 · 面授班第一期');

INSERT INTO `xianxiakecheng`
  (`kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `kechengjiage`, `kucun`, `shangkeshijian`, `shangkedizhi`, `kechengjianjie`, `faburiqi`)
SELECT '周末工作坊 · 实战演练', '线下工作坊', 'upload/kechengxinxi_kechengtupian2.jpg', 680, 20,
       DATE_ADD(NOW(), INTERVAL 25 DAY), '上海市徐汇区漕溪北路 88 号 创智中心 A 座 12F',
       '两天工作坊，含午餐。上课地址：上海市徐汇区漕溪北路 88 号创智中心 A 座 12F，请提前 15 分钟签到。', DATE(NOW())
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `xianxiakecheng` WHERE `kechengmingcheng` = '周末工作坊 · 实战演练');

INSERT INTO `xianxiakecheng`
  (`kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `kechengjiage`, `kucun`, `shangkeshijian`, `shangkedizhi`, `kechengjianjie`, `faburiqi`)
SELECT '线下公开课 · 已结束场次', '公开课', 'upload/kechengxinxi_kechengtupian3.jpg', 99, 0,
       DATE_SUB(NOW(), INTERVAL 3 DAY), '北京市海淀区中关村大街 27 号 报告厅',
       '该场次已结束，用于展示过期状态。上课地址：北京市海淀区中关村大街 27 号报告厅。', DATE(NOW())
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `xianxiakecheng` WHERE `kechengmingcheng` = '线下公开课 · 已结束场次');
