-- 需要测试「待支付 → 倒计时 → 自动/手动取消」时执行本脚本：
-- 会挑 2 门还有名额的线下课程，各生成 1 笔待支付订单（60 秒后自动取消，也可在页面上手动取消）
-- 用法：mysql -uroot -proot --default-character-set=utf8 education < db/2026-12-03-new-pending-order.sql

SET @c1 := (SELECT id FROM `xianxiakecheng` WHERE `kucun` > 0 AND `shangkeshijian` > NOW() ORDER BY id LIMIT 1);
SET @c2 := (SELECT id FROM `xianxiakecheng` WHERE `kucun` > 0 AND `shangkeshijian` > NOW() AND id <> @c1 ORDER BY id LIMIT 1);

UPDATE `xianxiakecheng` SET `kucun` = `kucun` - 1 WHERE `id` IN (@c1, @c2);

INSERT INTO `goumaixinxi`
  (`addtime`, `kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `goumaishijian`,
   `kechengjiage`, `zhanghao`, `shouji`, `crossuserid`, `crossrefid`, `crosstable`, `ispay`, `discussnum`)
SELECT NOW(), c.`kechengmingcheng`, c.`kechengfenlei`, c.`kechengtupian`, NOW(),
       c.`kechengjiage`, '账号1', '13823888881', 11, c.`id`, 'xianxiakecheng', '未支付', 0
FROM `xianxiakecheng` c
WHERE c.`id` IN (@c1, @c2);

SELECT m.`id`, m.`kechengmingcheng`, m.`ispay`, m.`addtime`, c.`kucun`
FROM `goumaixinxi` m JOIN `xianxiakecheng` c ON c.`id` = m.`crossrefid`
WHERE m.`ispay` = '未支付' AND m.`crosstable` = 'xianxiakecheng';
