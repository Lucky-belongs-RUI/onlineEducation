-- 把课程封面替换为 30 张独立 AI 封面（16:9，course_cover_01..30.jpg），并同步订单/收藏/课件的封面快照
-- 用法：mysql -uroot -proot --default-character-set=utf8 education < db/2026-12-03-course-covers.sql

-- 1) 线上课程 1..20 -> course_cover_01..20
UPDATE `kechengxinxi` SET `kechengtupian` = CONCAT('upload/course_cover_', LPAD(`id`, 2, '0'), '.jpg')
WHERE `id` BETWEEN 1 AND 20;

-- 2) 线下课程 1..10 -> course_cover_21..30
UPDATE `xianxiakecheng` SET `kechengtupian` = CONCAT('upload/course_cover_', LPAD(`id` + 20, 2, '0'), '.jpg')
WHERE `id` BETWEEN 1 AND 10;

-- 3) 订单里的封面快照按课程表刷新
UPDATE `goumaixinxi` m
JOIN `kechengxinxi` c ON m.`crosstable` = 'kechengxinxi' AND m.`crossrefid` = c.`id`
SET m.`kechengtupian` = c.`kechengtupian`
WHERE m.`crosstable` = 'kechengxinxi';

UPDATE `goumaixinxi` m
JOIN `xianxiakecheng` c ON m.`crosstable` = 'xianxiakecheng' AND m.`crossrefid` = c.`id`
SET m.`kechengtupian` = c.`kechengtupian`
WHERE m.`crosstable` = 'xianxiakecheng';

-- 4) 收藏里的封面快照
UPDATE `storeup` s
JOIN `kechengxinxi` c ON s.`tablename` = 'kechengxinxi' AND s.`refid` = c.`id`
SET s.`picture` = c.`kechengtupian`;

UPDATE `storeup` s
JOIN `xianxiakecheng` c ON s.`tablename` = 'xianxiakecheng' AND s.`refid` = c.`id`
SET s.`picture` = c.`kechengtupian`;

-- 5) 课件里的课程封面快照
UPDATE `kechengwenjian` w
JOIN `kechengxinxi` c ON w.`kechengmingcheng` = c.`kechengmingcheng`
SET w.`kechengtupian` = c.`kechengtupian`;

-- 校验：封面是否 30 张互不重复
SELECT COUNT(*) AS 课程数, COUNT(DISTINCT `kechengtupian`) AS 不同封面
FROM (
  SELECT `kechengtupian` FROM `kechengxinxi`
  UNION ALL
  SELECT `kechengtupian` FROM `xianxiakecheng`
) t;
