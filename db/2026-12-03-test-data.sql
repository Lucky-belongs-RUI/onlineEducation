-- 测试数据：清空业务表并写入课程 / 分类 / 订单 / 课件 / 公告 / 论坛 / 收藏 / 评论
-- 生成时间：2026-12-03  保留账号表：yonghu / users / token，保留配置：config / aboutus
SET NAMES utf8mb4;
USE education;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE `kechengxinxi`;
TRUNCATE TABLE `kechengfenlei`;
TRUNCATE TABLE `xianxiakecheng`;
TRUNCATE TABLE `xianxiakechengfenlei`;
TRUNCATE TABLE `goumaixinxi`;
TRUNCATE TABLE `kechengwenjian`;
TRUNCATE TABLE `news`;
TRUNCATE TABLE `newstype`;
TRUNCATE TABLE `forum`;
TRUNCATE TABLE `storeup`;
TRUNCATE TABLE `discussgoumaixinxi`;
SET FOREIGN_KEY_CHECKS = 1;

-- 线上课程分类
INSERT INTO `kechengfenlei` (`id`, `kechengfenlei`, `image`) VALUES
(1, '前端开发', 'upload/kechengfenlei_image1.jpg'),
(2, '后端开发', 'upload/kechengfenlei_image2.jpg'),
(3, '数据与 AI', 'upload/kechengfenlei_image3.jpg'),
(4, '设计基础', 'upload/kechengfenlei_image4.jpg'),
(5, '职场通用', 'upload/kechengfenlei_image5.jpg'),
(6, '云与运维', 'upload/kechengfenlei_image6.jpg');

-- 线下课程分类
INSERT INTO `xianxiakechengfenlei` (`id`, `kechengfenlei`) VALUES
(1, '面授集训'),
(2, '线下工作坊'),
(3, '企业内训'),
(4, '公开课'),
(5, '结营答辩');

-- 线上课程 20 门
INSERT INTO `kechengxinxi` (`id`, `addtime`, `kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `shipinjieshao`, `kechengjiage`, `kechengjianjie`, `faburiqi`, `clicktime`, `storeupnum`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 6 DAY), 'Vue3 + TypeScript 企业级实战', '前端开发', 'upload/kechengxinxi_kechengtupian1.jpg', '课程导学视频：Vue3 + TypeScript 企业级实战（共 6 分钟，介绍学习路径与配套资料）', 1280, '本课程围绕「Vue3 + TypeScript 企业级实战」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 16 DAY), 184),
(2, DATE_SUB(NOW(), INTERVAL 12 DAY), 'React 18 从入门到项目落地', '前端开发', 'upload/kechengxinxi_kechengtupian2.jpg', '课程导学视频：React 18 从入门到项目落地（共 6 分钟，介绍学习路径与配套资料）', 1080, '本课程围绕「React 18 从入门到项目落地」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 13 DAY), 63),
(3, DATE_SUB(NOW(), INTERVAL 21 DAY), '前端工程化：Vite 与构建优化', '前端开发', 'upload/kechengxinxi_kechengtupian3.jpg', '课程导学视频：前端工程化：Vite 与构建优化（共 6 分钟，介绍学习路径与配套资料）', 680, '本课程围绕「前端工程化：Vite 与构建优化」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 21 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY), 30),
(4, DATE_SUB(NOW(), INTERVAL 35 DAY), 'HTML/CSS 零基础到响应式布局', '前端开发', 'upload/kechengxinxi_kechengtupian4.jpg', '课程导学视频：HTML/CSS 零基础到响应式布局（共 6 分钟，介绍学习路径与配套资料）', 299, '本课程围绕「HTML/CSS 零基础到响应式布局」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 35 DAY), DATE_SUB(NOW(), INTERVAL 52 DAY), 103),
(5, DATE_SUB(NOW(), INTERVAL 44 DAY), '微信小程序开发实战', '前端开发', 'upload/kechengxinxi_kechengtupian5.jpg', '课程导学视频：微信小程序开发实战（共 6 分钟，介绍学习路径与配套资料）', 899, '本课程围绕「微信小程序开发实战」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 44 DAY), DATE_SUB(NOW(), INTERVAL 57 DAY), 226),
(6, DATE_SUB(NOW(), INTERVAL 3 DAY), 'Spring Boot 3 后端开发体系课', '后端开发', 'upload/kechengxinxi_kechengtupian6.jpg', '课程导学视频：Spring Boot 3 后端开发体系课（共 6 分钟，介绍学习路径与配套资料）', 1680, '本课程围绕「Spring Boot 3 后端开发体系课」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 23 DAY), 150),
(7, DATE_SUB(NOW(), INTERVAL 15 DAY), 'MyBatis-Plus 高效数据访问', '后端开发', 'upload/kechengxinxi_kechengtupian7.jpg', '课程导学视频：MyBatis-Plus 高效数据访问（共 6 分钟，介绍学习路径与配套资料）', 780, '本课程围绕「MyBatis-Plus 高效数据访问」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY), 27),
(8, DATE_SUB(NOW(), INTERVAL 28 DAY), 'Java 并发编程与性能调优', '后端开发', 'upload/kechengxinxi_kechengtupian8.jpg', '课程导学视频：Java 并发编程与性能调优（共 6 分钟，介绍学习路径与配套资料）', 1480, '本课程围绕「Java 并发编程与性能调优」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 43 DAY), 225),
(9, DATE_SUB(NOW(), INTERVAL 39 DAY), 'MySQL 索引与 SQL 优化实战', '后端开发', 'upload/kechengxinxi_kechengtupian1.jpg', '课程导学视频：MySQL 索引与 SQL 优化实战（共 6 分钟，介绍学习路径与配套资料）', 980, '本课程围绕「MySQL 索引与 SQL 优化实战」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 46 DAY), 243),
(10, DATE_SUB(NOW(), INTERVAL 2 DAY), 'Python 数据分析入门', '数据与 AI', 'upload/kechengxinxi_kechengtupian2.jpg', '课程导学视频：Python 数据分析入门（共 6 分钟，介绍学习路径与配套资料）', 599, '本课程围绕「Python 数据分析入门」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY), 222),
(11, DATE_SUB(NOW(), INTERVAL 9 DAY), '机器学习基础与 sklearn 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian3.jpg', '课程导学视频：机器学习基础与 sklearn 实战（共 6 分钟，介绍学习路径与配套资料）', 1980, '本课程围绕「机器学习基础与 sklearn 实战」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY), 121),
(12, DATE_SUB(NOW(), INTERVAL 17 DAY), '大模型应用开发：RAG 与 Agent', '数据与 AI', 'upload/kechengxinxi_kechengtupian4.jpg', '课程导学视频：大模型应用开发：RAG 与 Agent（共 6 分钟，介绍学习路径与配套资料）', 2680, '本课程围绕「大模型应用开发：RAG 与 Agent」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 17 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY), 50),
(13, DATE_SUB(NOW(), INTERVAL 26 DAY), '数据可视化：ECharts 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian5.jpg', '课程导学视频：数据可视化：ECharts 实战（共 6 分钟，介绍学习路径与配套资料）', 699, '本课程围绕「数据可视化：ECharts 实战」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 40 DAY), 233),
(14, DATE_SUB(NOW(), INTERVAL 31 DAY), 'UI 设计基础：从规范到组件库', '设计基础', 'upload/kechengxinxi_kechengtupian6.jpg', '课程导学视频：UI 设计基础：从规范到组件库（共 6 分钟，介绍学习路径与配套资料）', 880, '本课程围绕「UI 设计基础：从规范到组件库」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 31 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY), 120),
(15, DATE_SUB(NOW(), INTERVAL 48 DAY), '产品原型与交互设计入门', '设计基础', 'upload/kechengxinxi_kechengtupian7.jpg', '课程导学视频：产品原型与交互设计入门（共 6 分钟，介绍学习路径与配套资料）', 760, '本课程围绕「产品原型与交互设计入门」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 48 DAY), DATE_SUB(NOW(), INTERVAL 68 DAY), 23),
(16, DATE_SUB(NOW(), INTERVAL 5 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', '课程导学视频：职场沟通与结构化表达（共 6 分钟，介绍学习路径与配套资料）', 399, '本课程围绕「职场沟通与结构化表达」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 17 DAY), 176),
(17, DATE_SUB(NOW(), INTERVAL 19 DAY), '简历与面试：技术岗通关指南', '职场通用', 'upload/kechengxinxi_kechengtupian1.jpg', '课程导学视频：简历与面试：技术岗通关指南（共 6 分钟，介绍学习路径与配套资料）', 299, '本课程围绕「简历与面试：技术岗通关指南」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 19 DAY), DATE_SUB(NOW(), INTERVAL 20 DAY), 166),
(18, DATE_SUB(NOW(), INTERVAL 33 DAY), '项目管理实战：敏捷与看板', '职场通用', 'upload/kechengxinxi_kechengtupian2.jpg', '课程导学视频：项目管理实战：敏捷与看板（共 6 分钟，介绍学习路径与配套资料）', 1080, '本课程围绕「项目管理实战：敏捷与看板」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 40 DAY), 238),
(19, DATE_SUB(NOW(), INTERVAL 8 DAY), 'Docker 与 Kubernetes 入门到实践', '云与运维', 'upload/kechengxinxi_kechengtupian3.jpg', '课程导学视频：Docker 与 Kubernetes 入门到实践（共 6 分钟，介绍学习路径与配套资料）', 1580, '本课程围绕「Docker 与 Kubernetes 入门到实践」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 8 DAY), DATE_SUB(NOW(), INTERVAL 21 DAY), 226),
(20, DATE_SUB(NOW(), INTERVAL 24 DAY), 'Linux 服务器运维必修课', '云与运维', 'upload/kechengxinxi_kechengtupian4.jpg', '课程导学视频：Linux 服务器运维必修课（共 6 分钟，介绍学习路径与配套资料）', 899, '本课程围绕「Linux 服务器运维必修课」展开，共 32 课时，包含原理讲解、案例拆解与课后作业点评。适合有一定基础、希望系统提升的同学，学完可独立完成对应场景的项目落地。', DATE_SUB(CURDATE(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY), 43);

-- 线下课程 10 门（含已过期、名额紧张、售罄）
INSERT INTO `xianxiakecheng` (`id`, `addtime`, `kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `kechengjiage`, `kucun`, `shangkeshijian`, `shangkedizhi`, `kechengjianjie`, `faburiqi`, `storeupnum`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 24 DAY), '线下集训营 · 前端面授一期', '面授集训', 'upload/kechengxinxi_kechengtupian3.jpg', 3980, 9, DATE_ADD(NOW(), INTERVAL 12 DAY), '杭州市西湖区文三路 100 号 教学楼 3F-302', '线下集训营 · 前端面授一期｜本场为线下面授，限额 20 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：杭州市西湖区文三路 100 号 教学楼 3F-302，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 19 DAY), 88),
(2, DATE_SUB(NOW(), INTERVAL 39 DAY), '线下集训营 · Java 后端二期', '面授集训', 'upload/kechengxinxi_kechengtupian4.jpg', 4680, 4, DATE_ADD(NOW(), INTERVAL 20 DAY), '杭州市西湖区文三路 100 号 教学楼 4F-401', '线下集训营 · Java 后端二期｜本场为线下面授，限额 16 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：杭州市西湖区文三路 100 号 教学楼 4F-401，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 18 DAY), 77),
(3, DATE_SUB(NOW(), INTERVAL 6 DAY), '周末工作坊 · Vue3 实战演练', '线下工作坊', 'upload/kechengxinxi_kechengtupian5.jpg', 680, 16, DATE_ADD(NOW(), INTERVAL 8 DAY), '上海市徐汇区漕溪北路 88 号 创智中心 A 座 12F', '周末工作坊 · Vue3 实战演练｜本场为线下面授，限额 24 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：上海市徐汇区漕溪北路 88 号 创智中心 A 座 12F，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 16 DAY), 50),
(4, DATE_SUB(NOW(), INTERVAL 38 DAY), '周末工作坊 · 数据可视化手把手', '线下工作坊', 'upload/kechengxinxi_kechengtupian6.jpg', 580, 0, DATE_ADD(NOW(), INTERVAL 15 DAY), '上海市徐汇区漕溪北路 88 号 创智中心 A 座 9F', '周末工作坊 · 数据可视化手把手｜本场为线下面授，限额 18 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：上海市徐汇区漕溪北路 88 号 创智中心 A 座 9F，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 18 DAY), 12),
(5, DATE_SUB(NOW(), INTERVAL 14 DAY), '企业内训 · 研发效能提升专场', '企业内训', 'upload/kechengxinxi_kechengtupian7.jpg', 12800, 22, DATE_ADD(NOW(), INTERVAL 30 DAY), '北京市海淀区中关村大街 27 号 报告厅', '企业内训 · 研发效能提升专场｜本场为线下面授，限额 30 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：北京市海淀区中关村大街 27 号 报告厅，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 40 DAY), 109),
(6, DATE_SUB(NOW(), INTERVAL 10 DAY), '企业内训 · 大模型落地闭门会', '企业内训', 'upload/kechengxinxi_kechengtupian8.jpg', 19800, 2, DATE_ADD(NOW(), INTERVAL 42 DAY), '北京市海淀区中关村大街 27 号 会议中心 2F', '企业内训 · 大模型落地闭门会｜本场为线下面授，限额 12 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：北京市海淀区中关村大街 27 号 会议中心 2F，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 35 DAY), 105),
(7, DATE_SUB(NOW(), INTERVAL 5 DAY), '公开课 · 转行做前端的真实路径', '公开课', 'upload/kechengxinxi_kechengtupian1.jpg', 99, 41, DATE_ADD(NOW(), INTERVAL 5 DAY), '广州市天河区体育西路 191 号 中石化大厦 B 塔 18F', '公开课 · 转行做前端的真实路径｜本场为线下面授，限额 60 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：广州市天河区体育西路 191 号 中石化大厦 B 塔 18F，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 34 DAY), 98),
(8, DATE_SUB(NOW(), INTERVAL 18 DAY), '公开课 · 大厂面试真题解析', '公开课', 'upload/kechengxinxi_kechengtupian2.jpg', 129, 55, DATE_ADD(NOW(), INTERVAL 26 DAY), '深圳市南山区科技园南区 高新南七道 12 号', '公开课 · 大厂面试真题解析｜本场为线下面授，限额 80 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：深圳市南山区科技园南区 高新南七道 12 号，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 27 DAY), 36),
(9, DATE_SUB(NOW(), INTERVAL 11 DAY), '结营答辩 · 三期项目路演', '结营答辩', 'upload/kechengxinxi_kechengtupian3.jpg', 199, 33, DATE_ADD(NOW(), INTERVAL 3 DAY), '杭州市余杭区文一西路 969 号 梦想小镇 1 号楼', '结营答辩 · 三期项目路演｜本场为线下面授，限额 40 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：杭州市余杭区文一西路 969 号 梦想小镇 1 号楼，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 30 DAY), 6),
(10, DATE_SUB(NOW(), INTERVAL 15 DAY), '结营答辩 · 二期项目路演（已结束）', '结营答辩', 'upload/kechengxinxi_kechengtupian4.jpg', 199, 7, DATE_SUB(NOW(), INTERVAL 6 DAY), '杭州市余杭区文一西路 969 号 梦想小镇 1 号楼', '结营答辩 · 二期项目路演（已结束）｜本场为线下面授，限额 40 人。课程内容覆盖核心知识点讲解、现场实操与一对一答疑，课后提供完整讲义。上课地址：杭州市余杭区文一西路 969 号 梦想小镇 1 号楼，请提前 15 分钟到场签到并携带身份证件。', DATE_SUB(CURDATE(), INTERVAL 8 DAY), 108);

-- 订单 120 笔：线上 80（已支付55 / 未支付15 / 已取消10），线下 40（已支付30 / 待支付2 / 已取消8）
INSERT INTO `goumaixinxi` (`id`, `addtime`, `kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `goumaishijian`, `kechengjiage`, `zhanghao`, `shouji`, `crossuserid`, `crossrefid`, `crosstable`, `ispay`, `discussnum`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 11 DAY), 'Vue3 + TypeScript 企业级实战', '前端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 11 DAY), 1280, '账号8', '13823888888', 18, 1, 'kechengxinxi', '已支付', 1),
(2, DATE_SUB(NOW(), INTERVAL 22 DAY), 'React 18 从入门到项目落地', '前端开发', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 1080, '账号7', '13823888887', 17, 2, 'kechengxinxi', '已支付', 3),
(3, DATE_SUB(NOW(), INTERVAL 32 DAY), '前端工程化：Vite 与构建优化', '前端开发', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 32 DAY), 680, '账号5', '13823888885', 15, 3, 'kechengxinxi', '已支付', 0),
(4, DATE_SUB(NOW(), INTERVAL 55 DAY), 'HTML/CSS 零基础到响应式布局', '前端开发', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 55 DAY), 299, '账号5', '13823888885', 15, 4, 'kechengxinxi', '已支付', 3),
(5, DATE_SUB(NOW(), INTERVAL 4 DAY), '微信小程序开发实战', '前端开发', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 4 DAY), 899, '账号3', '13823888883', 13, 5, 'kechengxinxi', '已支付', 2),
(6, DATE_SUB(NOW(), INTERVAL 55 DAY), 'Spring Boot 3 后端开发体系课', '后端开发', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 55 DAY), 1680, '账号3', '13823888883', 13, 6, 'kechengxinxi', '已支付', 0),
(7, DATE_SUB(NOW(), INTERVAL 50 DAY), 'MyBatis-Plus 高效数据访问', '后端开发', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 50 DAY), 780, '账号5', '13823888885', 15, 7, 'kechengxinxi', '已支付', 1),
(8, DATE_SUB(NOW(), INTERVAL 1 DAY), 'Java 并发编程与性能调优', '后端开发', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 1 DAY), 1480, '账号5', '13823888885', 15, 8, 'kechengxinxi', '已支付', 3),
(9, DATE_SUB(NOW(), INTERVAL 22 DAY), 'MySQL 索引与 SQL 优化实战', '后端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 980, '账号7', '13823888887', 17, 9, 'kechengxinxi', '已支付', 0),
(10, DATE_SUB(NOW(), INTERVAL 21 DAY), 'Python 数据分析入门', '数据与 AI', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 21 DAY), 599, '账号6', '13823888886', 16, 10, 'kechengxinxi', '已支付', 1),
(11, DATE_SUB(NOW(), INTERVAL 22 DAY), '机器学习基础与 sklearn 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 1980, '账号7', '13823888887', 17, 11, 'kechengxinxi', '已支付', 3),
(12, DATE_SUB(NOW(), INTERVAL 13 DAY), '大模型应用开发：RAG 与 Agent', '数据与 AI', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 13 DAY), 2680, '账号8', '13823888888', 18, 12, 'kechengxinxi', '已支付', 1),
(13, DATE_SUB(NOW(), INTERVAL 22 DAY), '数据可视化：ECharts 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 699, '账号4', '13823888884', 14, 13, 'kechengxinxi', '已支付', 2),
(14, DATE_SUB(NOW(), INTERVAL 1 DAY), 'UI 设计基础：从规范到组件库', '设计基础', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 1 DAY), 880, '账号1', '13823888881', 11, 14, 'kechengxinxi', '已支付', 0),
(15, DATE_SUB(NOW(), INTERVAL 53 DAY), '产品原型与交互设计入门', '设计基础', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 53 DAY), 760, '账号1', '13823888881', 11, 15, 'kechengxinxi', '已支付', 2),
(16, DATE_SUB(NOW(), INTERVAL 19 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 19 DAY), 399, '账号4', '13823888884', 14, 16, 'kechengxinxi', '已支付', 1),
(17, DATE_SUB(NOW(), INTERVAL 11 DAY), '简历与面试：技术岗通关指南', '职场通用', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 11 DAY), 299, '账号5', '13823888885', 15, 17, 'kechengxinxi', '已支付', 1),
(18, DATE_SUB(NOW(), INTERVAL 13 DAY), '项目管理实战：敏捷与看板', '职场通用', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 13 DAY), 1080, '账号2', '13823888882', 12, 18, 'kechengxinxi', '已支付', 3),
(19, DATE_SUB(NOW(), INTERVAL 49 DAY), 'Docker 与 Kubernetes 入门到实践', '云与运维', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 49 DAY), 1580, '账号5', '13823888885', 15, 19, 'kechengxinxi', '已支付', 1),
(20, DATE_SUB(NOW(), INTERVAL 6 DAY), 'Linux 服务器运维必修课', '云与运维', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 6 DAY), 899, '账号4', '13823888884', 14, 20, 'kechengxinxi', '已支付', 3),
(21, DATE_SUB(NOW(), INTERVAL 56 DAY), 'Vue3 + TypeScript 企业级实战', '前端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 56 DAY), 1280, '账号7', '13823888887', 17, 1, 'kechengxinxi', '已支付', 0),
(22, DATE_SUB(NOW(), INTERVAL 42 DAY), 'React 18 从入门到项目落地', '前端开发', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 42 DAY), 1080, '账号3', '13823888883', 13, 2, 'kechengxinxi', '已支付', 3),
(23, DATE_SUB(NOW(), INTERVAL 55 DAY), '前端工程化：Vite 与构建优化', '前端开发', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 55 DAY), 680, '账号7', '13823888887', 17, 3, 'kechengxinxi', '已支付', 1),
(24, DATE_SUB(NOW(), INTERVAL 14 DAY), 'HTML/CSS 零基础到响应式布局', '前端开发', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 14 DAY), 299, '账号6', '13823888886', 16, 4, 'kechengxinxi', '已支付', 1),
(25, DATE_SUB(NOW(), INTERVAL 31 DAY), '微信小程序开发实战', '前端开发', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 31 DAY), 899, '账号7', '13823888887', 17, 5, 'kechengxinxi', '已支付', 2),
(26, DATE_SUB(NOW(), INTERVAL 57 DAY), 'Spring Boot 3 后端开发体系课', '后端开发', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 57 DAY), 1680, '账号3', '13823888883', 13, 6, 'kechengxinxi', '已支付', 3),
(27, DATE_SUB(NOW(), INTERVAL 51 DAY), 'MyBatis-Plus 高效数据访问', '后端开发', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 51 DAY), 780, '账号5', '13823888885', 15, 7, 'kechengxinxi', '已支付', 3),
(28, DATE_SUB(NOW(), INTERVAL 23 DAY), 'Java 并发编程与性能调优', '后端开发', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 23 DAY), 1480, '账号4', '13823888884', 14, 8, 'kechengxinxi', '已支付', 1),
(29, DATE_SUB(NOW(), INTERVAL 37 DAY), 'MySQL 索引与 SQL 优化实战', '后端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 37 DAY), 980, '账号2', '13823888882', 12, 9, 'kechengxinxi', '已支付', 2),
(30, DATE_SUB(NOW(), INTERVAL 40 DAY), 'Python 数据分析入门', '数据与 AI', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 40 DAY), 599, '账号3', '13823888883', 13, 10, 'kechengxinxi', '已支付', 3),
(31, DATE_SUB(NOW(), INTERVAL 15 DAY), '机器学习基础与 sklearn 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 15 DAY), 1980, '账号6', '13823888886', 16, 11, 'kechengxinxi', '已支付', 1),
(32, DATE_SUB(NOW(), INTERVAL 34 DAY), '大模型应用开发：RAG 与 Agent', '数据与 AI', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 34 DAY), 2680, '账号5', '13823888885', 15, 12, 'kechengxinxi', '已支付', 0),
(33, DATE_SUB(NOW(), INTERVAL 10 DAY), '数据可视化：ECharts 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 10 DAY), 699, '账号3', '13823888883', 13, 13, 'kechengxinxi', '已支付', 2),
(34, DATE_SUB(NOW(), INTERVAL 55 DAY), 'UI 设计基础：从规范到组件库', '设计基础', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 55 DAY), 880, '账号7', '13823888887', 17, 14, 'kechengxinxi', '已支付', 2),
(35, DATE_SUB(NOW(), INTERVAL 13 DAY), '产品原型与交互设计入门', '设计基础', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 13 DAY), 760, '账号1', '13823888881', 11, 15, 'kechengxinxi', '已支付', 3),
(36, DATE_SUB(NOW(), INTERVAL 53 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 53 DAY), 399, '账号4', '13823888884', 14, 16, 'kechengxinxi', '已支付', 2),
(37, DATE_SUB(NOW(), INTERVAL 60 DAY), '简历与面试：技术岗通关指南', '职场通用', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 60 DAY), 299, '账号5', '13823888885', 15, 17, 'kechengxinxi', '已支付', 1),
(38, DATE_SUB(NOW(), INTERVAL 58 DAY), '项目管理实战：敏捷与看板', '职场通用', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 58 DAY), 1080, '账号8', '13823888888', 18, 18, 'kechengxinxi', '已支付', 2),
(39, DATE_SUB(NOW(), INTERVAL 60 DAY), 'Docker 与 Kubernetes 入门到实践', '云与运维', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 60 DAY), 1580, '账号5', '13823888885', 15, 19, 'kechengxinxi', '已支付', 2),
(40, DATE_SUB(NOW(), INTERVAL 45 DAY), 'Linux 服务器运维必修课', '云与运维', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 45 DAY), 899, '账号2', '13823888882', 12, 20, 'kechengxinxi', '已支付', 1),
(41, DATE_SUB(NOW(), INTERVAL 14 DAY), 'Vue3 + TypeScript 企业级实战', '前端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 14 DAY), 1280, '账号3', '13823888883', 13, 1, 'kechengxinxi', '已支付', 3),
(42, DATE_SUB(NOW(), INTERVAL 21 DAY), 'React 18 从入门到项目落地', '前端开发', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 21 DAY), 1080, '账号4', '13823888884', 14, 2, 'kechengxinxi', '已支付', 2),
(43, DATE_SUB(NOW(), INTERVAL 48 DAY), '前端工程化：Vite 与构建优化', '前端开发', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 48 DAY), 680, '账号1', '13823888881', 11, 3, 'kechengxinxi', '已支付', 2),
(44, DATE_SUB(NOW(), INTERVAL 35 DAY), 'HTML/CSS 零基础到响应式布局', '前端开发', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 35 DAY), 299, '账号6', '13823888886', 16, 4, 'kechengxinxi', '已支付', 1),
(45, DATE_SUB(NOW(), INTERVAL 32 DAY), '微信小程序开发实战', '前端开发', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 32 DAY), 899, '账号4', '13823888884', 14, 5, 'kechengxinxi', '已支付', 1),
(46, DATE_SUB(NOW(), INTERVAL 36 DAY), 'Spring Boot 3 后端开发体系课', '后端开发', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 36 DAY), 1680, '账号7', '13823888887', 17, 6, 'kechengxinxi', '已支付', 1),
(47, DATE_SUB(NOW(), INTERVAL 19 DAY), 'MyBatis-Plus 高效数据访问', '后端开发', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 19 DAY), 780, '账号6', '13823888886', 16, 7, 'kechengxinxi', '已支付', 3),
(48, DATE_SUB(NOW(), INTERVAL 7 DAY), 'Java 并发编程与性能调优', '后端开发', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 7 DAY), 1480, '账号4', '13823888884', 14, 8, 'kechengxinxi', '已支付', 1),
(49, DATE_SUB(NOW(), INTERVAL 3 DAY), 'MySQL 索引与 SQL 优化实战', '后端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 3 DAY), 980, '账号3', '13823888883', 13, 9, 'kechengxinxi', '已支付', 0),
(50, DATE_SUB(NOW(), INTERVAL 37 DAY), 'Python 数据分析入门', '数据与 AI', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 37 DAY), 599, '账号2', '13823888882', 12, 10, 'kechengxinxi', '已支付', 1),
(51, DATE_SUB(NOW(), INTERVAL 27 DAY), '机器学习基础与 sklearn 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 27 DAY), 1980, '账号2', '13823888882', 12, 11, 'kechengxinxi', '已支付', 2),
(52, DATE_SUB(NOW(), INTERVAL 6 DAY), '大模型应用开发：RAG 与 Agent', '数据与 AI', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 6 DAY), 2680, '账号6', '13823888886', 16, 12, 'kechengxinxi', '已支付', 1),
(53, DATE_SUB(NOW(), INTERVAL 18 DAY), '数据可视化：ECharts 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 18 DAY), 699, '账号1', '13823888881', 11, 13, 'kechengxinxi', '已支付', 0),
(54, DATE_SUB(NOW(), INTERVAL 60 DAY), 'UI 设计基础：从规范到组件库', '设计基础', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 60 DAY), 880, '账号6', '13823888886', 16, 14, 'kechengxinxi', '已支付', 0),
(55, DATE_SUB(NOW(), INTERVAL 17 DAY), '产品原型与交互设计入门', '设计基础', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 17 DAY), 760, '账号8', '13823888888', 18, 15, 'kechengxinxi', '已支付', 3),
(56, DATE_SUB(NOW(), INTERVAL 22 DAY), '项目管理实战：敏捷与看板', '职场通用', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 1080, '账号2', '13823888882', 12, 18, 'kechengxinxi', '未支付', 0),
(57, DATE_SUB(NOW(), INTERVAL 14 DAY), 'Vue3 + TypeScript 企业级实战', '前端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 14 DAY), 1280, '账号6', '13823888886', 16, 1, 'kechengxinxi', '未支付', 0),
(58, DATE_SUB(NOW(), INTERVAL 15 DAY), 'React 18 从入门到项目落地', '前端开发', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 15 DAY), 1080, '账号7', '13823888887', 17, 2, 'kechengxinxi', '未支付', 0),
(59, DATE_SUB(NOW(), INTERVAL 23 DAY), '简历与面试：技术岗通关指南', '职场通用', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 23 DAY), 299, '账号7', '13823888887', 17, 17, 'kechengxinxi', '未支付', 0),
(60, DATE_SUB(NOW(), INTERVAL 17 DAY), '项目管理实战：敏捷与看板', '职场通用', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 17 DAY), 1080, '账号8', '13823888888', 18, 18, 'kechengxinxi', '未支付', 0),
(61, DATE_SUB(NOW(), INTERVAL 16 DAY), '产品原型与交互设计入门', '设计基础', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 16 DAY), 760, '账号5', '13823888885', 15, 15, 'kechengxinxi', '未支付', 0),
(62, DATE_SUB(NOW(), INTERVAL 15 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 15 DAY), 399, '账号4', '13823888884', 14, 16, 'kechengxinxi', '未支付', 0),
(63, DATE_SUB(NOW(), INTERVAL 28 DAY), 'Spring Boot 3 后端开发体系课', '后端开发', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 28 DAY), 1680, '账号8', '13823888888', 18, 6, 'kechengxinxi', '未支付', 0),
(64, DATE_SUB(NOW(), INTERVAL 25 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 25 DAY), 399, '账号4', '13823888884', 14, 16, 'kechengxinxi', '未支付', 0),
(65, DATE_SUB(NOW(), INTERVAL 7 DAY), 'UI 设计基础：从规范到组件库', '设计基础', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 7 DAY), 880, '账号6', '13823888886', 16, 14, 'kechengxinxi', '未支付', 0),
(66, DATE_SUB(NOW(), INTERVAL 26 DAY), 'Java 并发编程与性能调优', '后端开发', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 26 DAY), 1480, '账号2', '13823888882', 12, 8, 'kechengxinxi', '未支付', 0),
(67, DATE_SUB(NOW(), INTERVAL 1 DAY), 'Linux 服务器运维必修课', '云与运维', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 1 DAY), 899, '账号5', '13823888885', 15, 20, 'kechengxinxi', '未支付', 0),
(68, DATE_SUB(NOW(), INTERVAL 9 DAY), 'MyBatis-Plus 高效数据访问', '后端开发', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 9 DAY), 780, '账号7', '13823888887', 17, 7, 'kechengxinxi', '未支付', 0),
(69, DATE_SUB(NOW(), INTERVAL 22 DAY), '微信小程序开发实战', '前端开发', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 899, '账号2', '13823888882', 12, 5, 'kechengxinxi', '未支付', 0),
(70, DATE_SUB(NOW(), INTERVAL 9 DAY), 'MySQL 索引与 SQL 优化实战', '后端开发', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 9 DAY), 980, '账号1', '13823888881', 11, 9, 'kechengxinxi', '未支付', 0),
(71, DATE_SUB(NOW(), INTERVAL 16 DAY), 'Docker 与 Kubernetes 入门到实践', '云与运维', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 16 DAY), 1580, '账号3', '13823888883', 13, 19, 'kechengxinxi', '已取消', 0),
(72, DATE_SUB(NOW(), INTERVAL 24 DAY), '微信小程序开发实战', '前端开发', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 24 DAY), 899, '账号6', '13823888886', 16, 5, 'kechengxinxi', '已取消', 0),
(73, DATE_SUB(NOW(), INTERVAL 10 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 10 DAY), 399, '账号7', '13823888887', 17, 16, 'kechengxinxi', '已取消', 0),
(74, DATE_SUB(NOW(), INTERVAL 27 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 27 DAY), 399, '账号3', '13823888883', 13, 16, 'kechengxinxi', '已取消', 0),
(75, DATE_SUB(NOW(), INTERVAL 16 DAY), 'Python 数据分析入门', '数据与 AI', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 16 DAY), 599, '账号1', '13823888881', 11, 10, 'kechengxinxi', '已取消', 0),
(76, DATE_SUB(NOW(), INTERVAL 20 DAY), '数据可视化：ECharts 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 20 DAY), 699, '账号5', '13823888885', 15, 13, 'kechengxinxi', '已取消', 0),
(77, DATE_SUB(NOW(), INTERVAL 29 DAY), 'Spring Boot 3 后端开发体系课', '后端开发', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 29 DAY), 1680, '账号1', '13823888881', 11, 6, 'kechengxinxi', '已取消', 0),
(78, DATE_SUB(NOW(), INTERVAL 4 DAY), 'React 18 从入门到项目落地', '前端开发', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 4 DAY), 1080, '账号4', '13823888884', 14, 2, 'kechengxinxi', '已取消', 0),
(79, DATE_SUB(NOW(), INTERVAL 6 DAY), 'MyBatis-Plus 高效数据访问', '后端开发', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 6 DAY), 780, '账号6', '13823888886', 16, 7, 'kechengxinxi', '已取消', 0),
(80, DATE_SUB(NOW(), INTERVAL 17 DAY), '职场沟通与结构化表达', '职场通用', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 17 DAY), 399, '账号3', '13823888883', 13, 16, 'kechengxinxi', '已取消', 0),
(81, DATE_SUB(NOW(), INTERVAL 6 DAY), '线下集训营 · 前端面授一期', '面授集训', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 6 DAY), 3980, '账号4', '13823888884', 14, 1, 'xianxiakecheng', '已支付', 2),
(82, DATE_SUB(NOW(), INTERVAL 5 DAY), '线下集训营 · Java 后端二期', '面授集训', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 5 DAY), 4680, '账号4', '13823888884', 14, 2, 'xianxiakecheng', '已支付', 2),
(83, DATE_SUB(NOW(), INTERVAL 22 DAY), '周末工作坊 · Vue3 实战演练', '线下工作坊', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 680, '账号7', '13823888887', 17, 3, 'xianxiakecheng', '已支付', 2),
(84, DATE_SUB(NOW(), INTERVAL 17 DAY), '周末工作坊 · 数据可视化手把手', '线下工作坊', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 17 DAY), 580, '账号7', '13823888887', 17, 4, 'xianxiakecheng', '已支付', 0),
(85, DATE_SUB(NOW(), INTERVAL 23 DAY), '企业内训 · 研发效能提升专场', '企业内训', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 23 DAY), 12800, '账号5', '13823888885', 15, 5, 'xianxiakecheng', '已支付', 3),
(86, DATE_SUB(NOW(), INTERVAL 16 DAY), '企业内训 · 大模型落地闭门会', '企业内训', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 16 DAY), 19800, '账号3', '13823888883', 13, 6, 'xianxiakecheng', '已支付', 1),
(87, DATE_SUB(NOW(), INTERVAL 37 DAY), '公开课 · 转行做前端的真实路径', '公开课', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 37 DAY), 99, '账号6', '13823888886', 16, 7, 'xianxiakecheng', '已支付', 2),
(88, DATE_SUB(NOW(), INTERVAL 10 DAY), '公开课 · 大厂面试真题解析', '公开课', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 10 DAY), 129, '账号3', '13823888883', 13, 8, 'xianxiakecheng', '已支付', 1),
(89, DATE_SUB(NOW(), INTERVAL 18 DAY), '结营答辩 · 三期项目路演', '结营答辩', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 18 DAY), 199, '账号3', '13823888883', 13, 9, 'xianxiakecheng', '已支付', 2),
(90, DATE_SUB(NOW(), INTERVAL 27 DAY), '结营答辩 · 二期项目路演（已结束）', '结营答辩', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 27 DAY), 199, '账号8', '13823888888', 18, 10, 'xianxiakecheng', '已支付', 2),
(91, DATE_SUB(NOW(), INTERVAL 40 DAY), '线下集训营 · 前端面授一期', '面授集训', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 40 DAY), 3980, '账号7', '13823888887', 17, 1, 'xianxiakecheng', '已支付', 3),
(92, DATE_SUB(NOW(), INTERVAL 37 DAY), '线下集训营 · Java 后端二期', '面授集训', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 37 DAY), 4680, '账号1', '13823888881', 11, 2, 'xianxiakecheng', '已支付', 0),
(93, DATE_SUB(NOW(), INTERVAL 8 DAY), '周末工作坊 · Vue3 实战演练', '线下工作坊', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 8 DAY), 680, '账号8', '13823888888', 18, 3, 'xianxiakecheng', '已支付', 2),
(94, DATE_SUB(NOW(), INTERVAL 16 DAY), '周末工作坊 · 数据可视化手把手', '线下工作坊', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 16 DAY), 580, '账号8', '13823888888', 18, 4, 'xianxiakecheng', '已支付', 1),
(95, DATE_SUB(NOW(), INTERVAL 40 DAY), '企业内训 · 研发效能提升专场', '企业内训', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 40 DAY), 12800, '账号5', '13823888885', 15, 5, 'xianxiakecheng', '已支付', 0),
(96, DATE_SUB(NOW(), INTERVAL 12 DAY), '企业内训 · 大模型落地闭门会', '企业内训', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 12 DAY), 19800, '账号6', '13823888886', 16, 6, 'xianxiakecheng', '已支付', 3),
(97, DATE_SUB(NOW(), INTERVAL 9 DAY), '公开课 · 转行做前端的真实路径', '公开课', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 9 DAY), 99, '账号7', '13823888887', 17, 7, 'xianxiakecheng', '已支付', 3),
(98, DATE_SUB(NOW(), INTERVAL 13 DAY), '公开课 · 大厂面试真题解析', '公开课', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 13 DAY), 129, '账号6', '13823888886', 16, 8, 'xianxiakecheng', '已支付', 1),
(99, DATE_SUB(NOW(), INTERVAL 13 DAY), '结营答辩 · 三期项目路演', '结营答辩', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 13 DAY), 199, '账号8', '13823888888', 18, 9, 'xianxiakecheng', '已支付', 2),
(100, DATE_SUB(NOW(), INTERVAL 24 DAY), '结营答辩 · 二期项目路演（已结束）', '结营答辩', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 24 DAY), 199, '账号5', '13823888885', 15, 10, 'xianxiakecheng', '已支付', 2),
(101, DATE_SUB(NOW(), INTERVAL 10 DAY), '线下集训营 · 前端面授一期', '面授集训', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 10 DAY), 3980, '账号4', '13823888884', 14, 1, 'xianxiakecheng', '已支付', 0),
(102, DATE_SUB(NOW(), INTERVAL 14 DAY), '线下集训营 · Java 后端二期', '面授集训', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 14 DAY), 4680, '账号5', '13823888885', 15, 2, 'xianxiakecheng', '已支付', 2),
(103, DATE_SUB(NOW(), INTERVAL 18 DAY), '周末工作坊 · Vue3 实战演练', '线下工作坊', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 18 DAY), 680, '账号7', '13823888887', 17, 3, 'xianxiakecheng', '已支付', 2),
(104, DATE_SUB(NOW(), INTERVAL 30 DAY), '周末工作坊 · 数据可视化手把手', '线下工作坊', 'upload/kechengxinxi_kechengtupian6.jpg', DATE_SUB(NOW(), INTERVAL 30 DAY), 580, '账号7', '13823888887', 17, 4, 'xianxiakecheng', '已支付', 1),
(105, DATE_SUB(NOW(), INTERVAL 35 DAY), '企业内训 · 研发效能提升专场', '企业内训', 'upload/kechengxinxi_kechengtupian7.jpg', DATE_SUB(NOW(), INTERVAL 35 DAY), 12800, '账号1', '13823888881', 11, 5, 'xianxiakecheng', '已支付', 3),
(106, DATE_SUB(NOW(), INTERVAL 4 DAY), '企业内训 · 大模型落地闭门会', '企业内训', 'upload/kechengxinxi_kechengtupian8.jpg', DATE_SUB(NOW(), INTERVAL 4 DAY), 19800, '账号5', '13823888885', 15, 6, 'xianxiakecheng', '已支付', 0),
(107, DATE_SUB(NOW(), INTERVAL 5 DAY), '公开课 · 转行做前端的真实路径', '公开课', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 5 DAY), 99, '账号4', '13823888884', 14, 7, 'xianxiakecheng', '已支付', 1),
(108, DATE_SUB(NOW(), INTERVAL 32 DAY), '公开课 · 大厂面试真题解析', '公开课', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 32 DAY), 129, '账号5', '13823888885', 15, 8, 'xianxiakecheng', '已支付', 3),
(109, DATE_SUB(NOW(), INTERVAL 26 DAY), '结营答辩 · 三期项目路演', '结营答辩', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 26 DAY), 199, '账号1', '13823888881', 11, 9, 'xianxiakecheng', '已支付', 2),
(110, DATE_SUB(NOW(), INTERVAL 34 DAY), '结营答辩 · 二期项目路演（已结束）', '结营答辩', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 34 DAY), 199, '账号3', '13823888883', 13, 10, 'xianxiakecheng', '已支付', 0),
(111, NOW(), '周末工作坊 · Vue3 实战演练', '线下工作坊', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 0 DAY), 680, '账号8', '13823888888', 18, 3, 'xianxiakecheng', '未支付', 0),
(112, NOW(), '结营答辩 · 三期项目路演', '结营答辩', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 0 DAY), 199, '账号1', '13823888881', 11, 9, 'xianxiakecheng', '未支付', 0),
(113, DATE_SUB(NOW(), INTERVAL 34 DAY), '公开课 · 转行做前端的真实路径', '公开课', 'upload/kechengxinxi_kechengtupian1.jpg', DATE_SUB(NOW(), INTERVAL 34 DAY), 99, '账号6', '13823888886', 16, 7, 'xianxiakecheng', '已取消', 0),
(114, DATE_SUB(NOW(), INTERVAL 11 DAY), '线下集训营 · 前端面授一期', '面授集训', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 11 DAY), 3980, '账号4', '13823888884', 14, 1, 'xianxiakecheng', '已取消', 0),
(115, DATE_SUB(NOW(), INTERVAL 11 DAY), '线下集训营 · Java 后端二期', '面授集训', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 11 DAY), 4680, '账号4', '13823888884', 14, 2, 'xianxiakecheng', '已取消', 0),
(116, DATE_SUB(NOW(), INTERVAL 28 DAY), '结营答辩 · 二期项目路演（已结束）', '结营答辩', 'upload/kechengxinxi_kechengtupian4.jpg', DATE_SUB(NOW(), INTERVAL 28 DAY), 199, '账号8', '13823888888', 18, 10, 'xianxiakecheng', '已取消', 0),
(117, DATE_SUB(NOW(), INTERVAL 29 DAY), '公开课 · 大厂面试真题解析', '公开课', 'upload/kechengxinxi_kechengtupian2.jpg', DATE_SUB(NOW(), INTERVAL 29 DAY), 129, '账号6', '13823888886', 16, 8, 'xianxiakecheng', '已取消', 0),
(118, DATE_SUB(NOW(), INTERVAL 22 DAY), '结营答辩 · 三期项目路演', '结营答辩', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 22 DAY), 199, '账号6', '13823888886', 16, 9, 'xianxiakecheng', '已取消', 0),
(119, DATE_SUB(NOW(), INTERVAL 35 DAY), '结营答辩 · 三期项目路演', '结营答辩', 'upload/kechengxinxi_kechengtupian3.jpg', DATE_SUB(NOW(), INTERVAL 35 DAY), 199, '账号2', '13823888882', 12, 9, 'xianxiakecheng', '已取消', 0),
(120, DATE_SUB(NOW(), INTERVAL 26 DAY), '周末工作坊 · Vue3 实战演练', '线下工作坊', 'upload/kechengxinxi_kechengtupian5.jpg', DATE_SUB(NOW(), INTERVAL 26 DAY), 680, '账号8', '13823888888', 18, 3, 'xianxiakecheng', '已取消', 0);

-- 课件 12 份（关联线上课程）
INSERT INTO `kechengwenjian` (`id`, `addtime`, `kechengmingcheng`, `kechengfenlei`, `kechengtupian`, `wenjianxinxi`, `zhanghao`, `shouji`, `xinxibeizhu`, `fasongshijian`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 26 DAY), 'Vue3 + TypeScript 企业级实战', '前端开发', 'upload/kechengxinxi_kechengtupian1.jpg', 'upload/courseware_1.pdf', '账号1', '13823888881', '第 1 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 26 DAY)),
(2, DATE_SUB(NOW(), INTERVAL 15 DAY), 'React 18 从入门到项目落地', '前端开发', 'upload/kechengxinxi_kechengtupian2.jpg', 'upload/courseware_2.pdf', '账号2', '13823888882', '第 2 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, DATE_SUB(NOW(), INTERVAL 13 DAY), '前端工程化：Vite 与构建优化', '前端开发', 'upload/kechengxinxi_kechengtupian3.jpg', 'upload/courseware_3.pdf', '账号3', '13823888883', '第 3 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 26 DAY)),
(4, DATE_SUB(NOW(), INTERVAL 23 DAY), 'HTML/CSS 零基础到响应式布局', '前端开发', 'upload/kechengxinxi_kechengtupian4.jpg', 'upload/courseware_4.pdf', '账号4', '13823888884', '第 4 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 18 DAY)),
(5, DATE_SUB(NOW(), INTERVAL 13 DAY), '微信小程序开发实战', '前端开发', 'upload/kechengxinxi_kechengtupian5.jpg', 'upload/courseware_5.pdf', '账号5', '13823888885', '第 5 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 8 DAY)),
(6, DATE_SUB(NOW(), INTERVAL 20 DAY), 'Spring Boot 3 后端开发体系课', '后端开发', 'upload/kechengxinxi_kechengtupian6.jpg', 'upload/courseware_6.pdf', '账号6', '13823888886', '第 6 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 18 DAY)),
(7, DATE_SUB(NOW(), INTERVAL 3 DAY), 'MyBatis-Plus 高效数据访问', '后端开发', 'upload/kechengxinxi_kechengtupian7.jpg', 'upload/courseware_7.pdf', '账号7', '13823888887', '第 7 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 16 DAY)),
(8, DATE_SUB(NOW(), INTERVAL 24 DAY), 'Java 并发编程与性能调优', '后端开发', 'upload/kechengxinxi_kechengtupian8.jpg', 'upload/courseware_8.pdf', '账号8', '13823888888', '第 8 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 7 DAY)),
(9, DATE_SUB(NOW(), INTERVAL 16 DAY), 'MySQL 索引与 SQL 优化实战', '后端开发', 'upload/kechengxinxi_kechengtupian1.jpg', 'upload/courseware_1.pdf', '账号1', '13823888881', '第 9 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 13 DAY)),
(10, DATE_SUB(NOW(), INTERVAL 19 DAY), 'Python 数据分析入门', '数据与 AI', 'upload/kechengxinxi_kechengtupian2.jpg', 'upload/courseware_2.pdf', '账号2', '13823888882', '第 10 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 16 DAY)),
(11, DATE_SUB(NOW(), INTERVAL 7 DAY), '机器学习基础与 sklearn 实战', '数据与 AI', 'upload/kechengxinxi_kechengtupian3.jpg', 'upload/courseware_3.pdf', '账号3', '13823888883', '第 11 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 20 DAY)),
(12, DATE_SUB(NOW(), INTERVAL 5 DAY), '大模型应用开发：RAG 与 Agent', '数据与 AI', 'upload/kechengxinxi_kechengtupian4.jpg', 'upload/courseware_4.pdf', '账号4', '13823888884', '第 12 讲配套讲义与练习答案', DATE_SUB(NOW(), INTERVAL 12 DAY));

-- 公告 8 条
INSERT INTO `news` (`id`, `addtime`, `title`, `introduction`, `name`, `headportrait`, `clicknum`, `clicktime`, `thumbsupnum`, `crazilynum`, `storeupnum`, `picture`, `content`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 1 DAY), '课栈平台正式上线：线上课程与线下集训同步开放', '平台已完成改版，线上课程支持在线购买与课件下载，线下课程按场次售卖名额。', '课栈运营团队', 'upload/yonghu_touxiang1.jpg', 300, DATE_SUB(NOW(), INTERVAL 0 DAY), 12, 10, 21, 'upload/news_picture1.jpg', '平台已完成改版，线上课程支持在线购买与课件下载，线下课程按场次售卖名额。<p>详细说明：平台已完成改版，线上课程支持在线购买与课件下载，线下课程按场次售卖名额。如有疑问，可在互动交流区留言，或联系在线客服。</p>'),
(2, DATE_SUB(NOW(), INTERVAL 5 DAY), '12 月线下集训营排期公布', '杭州、上海、北京三地共 6 个场次的线下集训已开放报名，名额有限，报满即止。', '课栈运营团队', 'upload/yonghu_touxiang2.jpg', 84, DATE_SUB(NOW(), INTERVAL 1 DAY), 32, 3, 13, 'upload/news_picture2.jpg', '杭州、上海、北京三地共 6 个场次的线下集训已开放报名，名额有限，报满即止。<p>详细说明：杭州、上海、北京三地共 6 个场次的线下集训已开放报名，名额有限，报满即止。如有疑问，可在互动交流区留言，或联系在线客服。</p>'),
(3, DATE_SUB(NOW(), INTERVAL 9 DAY), '关于线下课程名额与退改规则的说明', '线下课程下单后名额立即占用，请在下单后 1 分钟内完成支付，超时订单将自动取消并释放名额。', '课栈运营团队', 'upload/yonghu_touxiang3.jpg', 249, DATE_SUB(NOW(), INTERVAL 2 DAY), 39, 4, 15, 'upload/news_picture3.jpg', '线下课程下单后名额立即占用，请在下单后 1 分钟内完成支付，超时订单将自动取消并释放名额。<p>详细说明：线下课程下单后名额立即占用，请在下单后 1 分钟内完成支付，超时订单将自动取消并释放名额。如有疑问，可在互动交流区留言，或联系在线客服。</p>'),
(4, DATE_SUB(NOW(), INTERVAL 13 DAY), '新版课件下载中心使用指南', '购买课程后可在课程详情页或会员中心下载课件，支持 PDF 在线预览。', '课栈运营团队', 'upload/yonghu_touxiang4.jpg', 55, DATE_SUB(NOW(), INTERVAL 3 DAY), 23, 10, 17, 'upload/news_picture4.jpg', '购买课程后可在课程详情页或会员中心下载课件，支持 PDF 在线预览。<p>详细说明：购买课程后可在课程详情页或会员中心下载课件，支持 PDF 在线预览。如有疑问，可在互动交流区留言，或联系在线客服。</p>'),
(5, DATE_SUB(NOW(), INTERVAL 17 DAY), '冬季学习计划：给零基础同学的 6 周路线', '从 HTML/CSS 到 Vue3，为你拆解 6 周可执行的学习路径与每周练习任务。', '课栈运营团队', 'upload/yonghu_touxiang5.jpg', 159, DATE_SUB(NOW(), INTERVAL 4 DAY), 11, 7, 9, 'upload/news_picture5.jpg', '从 HTML/CSS 到 Vue3，为你拆解 6 周可执行的学习路径与每周练习任务。<p>详细说明：从 HTML/CSS 到 Vue3，为你拆解 6 周可执行的学习路径与每周练习任务。如有疑问，可在互动交流区留言，或联系在线客服。</p>'),
(6, DATE_SUB(NOW(), INTERVAL 21 DAY), '互动交流区使用规范（试行）', '发帖请选择对应板块，禁止发布广告与无关内容，违规帖会被删除。', '课栈运营团队', 'upload/yonghu_touxiang6.jpg', 384, DATE_SUB(NOW(), INTERVAL 5 DAY), 5, 4, 4, 'upload/news_picture6.jpg', '发帖请选择对应板块，禁止发布广告与无关内容，违规帖会被删除。<p>详细说明：发帖请选择对应板块，禁止发布广告与无关内容，违规帖会被删除。如有疑问，可在互动交流区留言，或联系在线客服。</p>'),
(7, DATE_SUB(NOW(), INTERVAL 25 DAY), '课程视频清晰度与倍速说明', '部分课程已支持 1080P 与 1.5 倍速播放，若加载缓慢可切换清晰度。', '课栈运营团队', 'upload/yonghu_touxiang7.jpg', 405, DATE_SUB(NOW(), INTERVAL 6 DAY), 12, 1, 8, 'upload/news_picture7.jpg', '部分课程已支持 1080P 与 1.5 倍速播放，若加载缓慢可切换清晰度。<p>详细说明：部分课程已支持 1080P 与 1.5 倍速播放，若加载缓慢可切换清晰度。如有疑问，可在互动交流区留言，或联系在线客服。</p>'),
(8, DATE_SUB(NOW(), INTERVAL 29 DAY), '客服与答疑时间调整通知', '工作日 9:00-21:00 在线答疑，节假日响应可能延后，请优先在互动交流区提问。', '课栈运营团队', 'upload/yonghu_touxiang8.jpg', 266, DATE_SUB(NOW(), INTERVAL 7 DAY), 29, 8, 20, 'upload/news_picture8.jpg', '工作日 9:00-21:00 在线答疑，节假日响应可能延后，请优先在互动交流区提问。<p>详细说明：工作日 9:00-21:00 在线答疑，节假日响应可能延后，请优先在互动交流区提问。如有疑问，可在互动交流区留言，或联系在线客服。</p>');

-- 互动交流 10 个主帖 + 8 条回复
INSERT INTO `forum` (`id`, `addtime`, `title`, `content`, `parentid`, `userid`, `username`, `avatarurl`, `isdone`, `istop`, `toptime`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 1 DAY), '线下集训营值得报吗？和网课比有什么区别', '在纠结报线下还是线上，线下贵不少，想听听上过的同学怎么说。', NULL, 11, '姓名1', 'upload/yonghu_touxiang1.jpg', '否', 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, DATE_SUB(NOW(), INTERVAL 2 DAY), 'Vue3 组合式 API 里 watch 和 watchEffect 怎么选', '看文档还是有点糊，实际项目里大家都是怎么判断的？', NULL, 12, '姓名2', 'upload/yonghu_touxiang2.jpg', '否', 0, NULL),
(3, DATE_SUB(NOW(), INTERVAL 3 DAY), '分享：我用 6 周从零做出第一个项目', '把每周的学习内容和踩过的坑整理了一下，希望对零基础的同学有帮助。', NULL, 13, '姓名3', 'upload/yonghu_touxiang3.jpg', '否', 0, NULL),
(4, DATE_SUB(NOW(), INTERVAL 4 DAY), '线下课的名额为什么会被释放？', '刚才下单没付款，过一会儿名额又回来了，是系统自动处理吗？', NULL, 14, '姓名4', 'upload/yonghu_touxiang4.jpg', '否', 0, NULL),
(5, DATE_SUB(NOW(), INTERVAL 5 DAY), '求推荐：想转行前端，先学哪个方向', '目前在做测试，想转前端，纠结先补基础还是直接上框架。', NULL, 15, '姓名5', 'upload/yonghu_touxiang5.jpg', '否', 0, NULL),
(6, DATE_SUB(NOW(), INTERVAL 6 DAY), 'MyBatis-Plus 分页查不出总数的排查记录', '踩了个坑，记录一下：wrapper 里加了 groupBy 之后 count 就不对了。', NULL, 16, '姓名6', 'upload/yonghu_touxiang6.jpg', '否', 0, NULL),
(7, DATE_SUB(NOW(), INTERVAL 7 DAY), '课件能下载到本地吗？', '想离线看，找不到下载入口，是我没找到还是暂不支持？', NULL, 17, '姓名7', 'upload/yonghu_touxiang7.jpg', '否', 0, NULL),
(8, DATE_SUB(NOW(), INTERVAL 8 DAY), '关于课程更新频率的建议', '希望老课程也能跟着框架版本更新一下，有些示例跑不起来了。', NULL, 18, '姓名8', 'upload/yonghu_touxiang8.jpg', '否', 0, NULL),
(9, DATE_SUB(NOW(), INTERVAL 9 DAY), '面试被问到 MySQL 索引失效的场景', '整理了 8 个常见失效场景，欢迎补充。', NULL, 11, '姓名1', 'upload/yonghu_touxiang1.jpg', '否', 0, NULL),
(10, DATE_SUB(NOW(), INTERVAL 10 DAY), '结营答辩是怎么组织的？', '想了解一下答辩形式，是线上还是线下，需要准备什么材料。', NULL, 12, '姓名2', 'upload/yonghu_touxiang2.jpg', '否', 0, NULL),
(11, DATE_SUB(NOW(), INTERVAL 3 DAY), NULL, '回复：想了解一下答辩形式，是线上还是线下，需要准备什么材料。', 3, 14, '姓名4', 'upload/yonghu_touxiang1.jpg', '否', 0, NULL),
(12, DATE_SUB(NOW(), INTERVAL 3 DAY), NULL, '回复：把每周的学习内容和踩过的坑整理了一下，希望对零基础的同学有帮助。', 7, 15, '姓名5', 'upload/yonghu_touxiang2.jpg', '否', 0, NULL),
(13, DATE_SUB(NOW(), INTERVAL 2 DAY), NULL, '回复：整理了 8 个常见失效场景，欢迎补充。', 6, 16, '姓名6', 'upload/yonghu_touxiang3.jpg', '否', 0, NULL),
(14, DATE_SUB(NOW(), INTERVAL 4 DAY), NULL, '回复：踩了个坑，记录一下：wrapper 里加了 groupBy 之后 count 就不对了。', 2, 17, '姓名7', 'upload/yonghu_touxiang4.jpg', '否', 0, NULL),
(15, DATE_SUB(NOW(), INTERVAL 5 DAY), NULL, '回复：踩了个坑，记录一下：wrapper 里加了 groupBy 之后 count 就不对了。', 6, 18, '姓名8', 'upload/yonghu_touxiang5.jpg', '否', 0, NULL),
(16, DATE_SUB(NOW(), INTERVAL 5 DAY), NULL, '回复：把每周的学习内容和踩过的坑整理了一下，希望对零基础的同学有帮助。', 10, 11, '姓名1', 'upload/yonghu_touxiang6.jpg', '否', 0, NULL),
(17, DATE_SUB(NOW(), INTERVAL 5 DAY), NULL, '回复：把每周的学习内容和踩过的坑整理了一下，希望对零基础的同学有帮助。', 4, 12, '姓名2', 'upload/yonghu_touxiang7.jpg', '否', 0, NULL),
(18, DATE_SUB(NOW(), INTERVAL 2 DAY), NULL, '回复：看文档还是有点糊，实际项目里大家都是怎么判断的？', 9, 13, '姓名3', 'upload/yonghu_touxiang8.jpg', '否', 0, NULL);

-- 收藏 25 条
INSERT INTO `storeup` (`id`, `addtime`, `userid`, `refid`, `tablename`, `name`, `picture`, `type`, `inteltype`, `remark`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 3 DAY), 11, 1, 'xianxiakecheng', '线下集训营 · 前端面授一期', 'upload/kechengxinxi_kechengtupian3.jpg', '1', '面授集训', NULL),
(2, DATE_SUB(NOW(), INTERVAL 33 DAY), 12, 2, 'kechengxinxi', 'React 18 从入门到项目落地', 'upload/kechengxinxi_kechengtupian2.jpg', '1', '前端开发', NULL),
(3, DATE_SUB(NOW(), INTERVAL 14 DAY), 13, 3, 'kechengxinxi', '前端工程化：Vite 与构建优化', 'upload/kechengxinxi_kechengtupian3.jpg', '1', '前端开发', NULL),
(4, DATE_SUB(NOW(), INTERVAL 25 DAY), 14, 4, 'xianxiakecheng', '周末工作坊 · 数据可视化手把手', 'upload/kechengxinxi_kechengtupian6.jpg', '1', '线下工作坊', NULL),
(5, DATE_SUB(NOW(), INTERVAL 13 DAY), 15, 5, 'kechengxinxi', '微信小程序开发实战', 'upload/kechengxinxi_kechengtupian5.jpg', '1', '前端开发', NULL),
(6, DATE_SUB(NOW(), INTERVAL 30 DAY), 16, 6, 'kechengxinxi', 'Spring Boot 3 后端开发体系课', 'upload/kechengxinxi_kechengtupian6.jpg', '1', '后端开发', NULL),
(7, DATE_SUB(NOW(), INTERVAL 33 DAY), 17, 7, 'xianxiakecheng', '公开课 · 转行做前端的真实路径', 'upload/kechengxinxi_kechengtupian1.jpg', '1', '公开课', NULL),
(8, DATE_SUB(NOW(), INTERVAL 7 DAY), 18, 8, 'kechengxinxi', 'Java 并发编程与性能调优', 'upload/kechengxinxi_kechengtupian8.jpg', '1', '后端开发', NULL),
(9, DATE_SUB(NOW(), INTERVAL 18 DAY), 11, 9, 'kechengxinxi', 'MySQL 索引与 SQL 优化实战', 'upload/kechengxinxi_kechengtupian1.jpg', '1', '后端开发', NULL),
(10, DATE_SUB(NOW(), INTERVAL 14 DAY), 12, 10, 'xianxiakecheng', '结营答辩 · 二期项目路演（已结束）', 'upload/kechengxinxi_kechengtupian4.jpg', '1', '结营答辩', NULL),
(11, DATE_SUB(NOW(), INTERVAL 11 DAY), 13, 11, 'kechengxinxi', '机器学习基础与 sklearn 实战', 'upload/kechengxinxi_kechengtupian3.jpg', '1', '数据与 AI', NULL),
(12, DATE_SUB(NOW(), INTERVAL 24 DAY), 14, 12, 'kechengxinxi', '大模型应用开发：RAG 与 Agent', 'upload/kechengxinxi_kechengtupian4.jpg', '1', '数据与 AI', NULL),
(13, DATE_SUB(NOW(), INTERVAL 2 DAY), 15, 3, 'xianxiakecheng', '周末工作坊 · Vue3 实战演练', 'upload/kechengxinxi_kechengtupian5.jpg', '1', '线下工作坊', NULL),
(14, DATE_SUB(NOW(), INTERVAL 36 DAY), 16, 14, 'kechengxinxi', 'UI 设计基础：从规范到组件库', 'upload/kechengxinxi_kechengtupian6.jpg', '1', '设计基础', NULL),
(15, DATE_SUB(NOW(), INTERVAL 16 DAY), 17, 15, 'kechengxinxi', '产品原型与交互设计入门', 'upload/kechengxinxi_kechengtupian7.jpg', '1', '设计基础', NULL),
(16, DATE_SUB(NOW(), INTERVAL 15 DAY), 18, 6, 'xianxiakecheng', '企业内训 · 大模型落地闭门会', 'upload/kechengxinxi_kechengtupian8.jpg', '1', '企业内训', NULL),
(17, DATE_SUB(NOW(), INTERVAL 40 DAY), 11, 17, 'kechengxinxi', '简历与面试：技术岗通关指南', 'upload/kechengxinxi_kechengtupian1.jpg', '1', '职场通用', NULL),
(18, DATE_SUB(NOW(), INTERVAL 34 DAY), 12, 18, 'kechengxinxi', '项目管理实战：敏捷与看板', 'upload/kechengxinxi_kechengtupian2.jpg', '1', '职场通用', NULL),
(19, DATE_SUB(NOW(), INTERVAL 37 DAY), 13, 9, 'xianxiakecheng', '结营答辩 · 三期项目路演', 'upload/kechengxinxi_kechengtupian3.jpg', '1', '结营答辩', NULL),
(20, DATE_SUB(NOW(), INTERVAL 7 DAY), 14, 20, 'kechengxinxi', 'Linux 服务器运维必修课', 'upload/kechengxinxi_kechengtupian4.jpg', '1', '云与运维', NULL),
(21, DATE_SUB(NOW(), INTERVAL 18 DAY), 15, 1, 'kechengxinxi', 'Vue3 + TypeScript 企业级实战', 'upload/kechengxinxi_kechengtupian1.jpg', '1', '前端开发', NULL),
(22, DATE_SUB(NOW(), INTERVAL 28 DAY), 16, 2, 'xianxiakecheng', '线下集训营 · Java 后端二期', 'upload/kechengxinxi_kechengtupian4.jpg', '1', '面授集训', NULL),
(23, DATE_SUB(NOW(), INTERVAL 13 DAY), 17, 3, 'kechengxinxi', '前端工程化：Vite 与构建优化', 'upload/kechengxinxi_kechengtupian3.jpg', '1', '前端开发', NULL),
(24, DATE_SUB(NOW(), INTERVAL 1 DAY), 18, 4, 'kechengxinxi', 'HTML/CSS 零基础到响应式布局', 'upload/kechengxinxi_kechengtupian4.jpg', '1', '前端开发', NULL),
(25, DATE_SUB(NOW(), INTERVAL 40 DAY), 11, 5, 'xianxiakecheng', '企业内训 · 研发效能提升专场', 'upload/kechengxinxi_kechengtupian7.jpg', '1', '企业内训', NULL);

-- 订单评论 15 条
INSERT INTO `discussgoumaixinxi` (`id`, `addtime`, `refid`, `userid`, `avatarurl`, `nickname`, `content`, `reply`) VALUES
(1, DATE_SUB(NOW(), INTERVAL 7 DAY), 78, 11, 'upload/yonghu_touxiang1.jpg', '姓名1', '线下场地不错，签到和午餐都安排得挺顺。', '感谢反馈，已记录。'),
(2, DATE_SUB(NOW(), INTERVAL 30 DAY), 12, 12, 'upload/yonghu_touxiang2.jpg', '姓名2', '整体满意，就是上课时间有点早。', NULL),
(3, DATE_SUB(NOW(), INTERVAL 14 DAY), 38, 13, 'upload/yonghu_touxiang3.jpg', '姓名3', '答疑很及时，群里问的问题当晚就回了。', NULL),
(4, DATE_SUB(NOW(), INTERVAL 20 DAY), 2, 14, 'upload/yonghu_touxiang4.jpg', '姓名4', '线下场地不错，签到和午餐都安排得挺顺。', NULL),
(5, DATE_SUB(NOW(), INTERVAL 2 DAY), 106, 15, 'upload/yonghu_touxiang5.jpg', '姓名5', '整体满意，就是上课时间有点早。', '感谢反馈，已记录。'),
(6, DATE_SUB(NOW(), INTERVAL 17 DAY), 51, 16, 'upload/yonghu_touxiang6.jpg', '姓名6', '实战部分最有价值，直接能用在工作里。', NULL),
(7, DATE_SUB(NOW(), INTERVAL 27 DAY), 17, 17, 'upload/yonghu_touxiang7.jpg', '姓名7', '希望能补充一些进阶案例。', NULL),
(8, DATE_SUB(NOW(), INTERVAL 11 DAY), 72, 18, 'upload/yonghu_touxiang8.jpg', '姓名8', '答疑很及时，群里问的问题当晚就回了。', NULL),
(9, DATE_SUB(NOW(), INTERVAL 1 DAY), 71, 11, 'upload/yonghu_touxiang1.jpg', '姓名1', '线下场地不错，签到和午餐都安排得挺顺。', '感谢反馈，已记录。'),
(10, DATE_SUB(NOW(), INTERVAL 5 DAY), 33, 12, 'upload/yonghu_touxiang2.jpg', '姓名2', '内容比预期扎实，就是节奏有点快，需要课后多练。', NULL),
(11, DATE_SUB(NOW(), INTERVAL 21 DAY), 64, 13, 'upload/yonghu_touxiang3.jpg', '姓名3', '老师讲得很细，作业点评也到位，收获很大。', NULL),
(12, DATE_SUB(NOW(), INTERVAL 19 DAY), 11, 14, 'upload/yonghu_touxiang4.jpg', '姓名4', '实战部分最有价值，直接能用在工作里。', NULL),
(13, DATE_SUB(NOW(), INTERVAL 20 DAY), 115, 15, 'upload/yonghu_touxiang5.jpg', '姓名5', '老师讲得很细，作业点评也到位，收获很大。', '感谢反馈，已记录。'),
(14, DATE_SUB(NOW(), INTERVAL 15 DAY), 87, 16, 'upload/yonghu_touxiang6.jpg', '姓名6', '性价比不错，适合入门。', NULL),
(15, DATE_SUB(NOW(), INTERVAL 16 DAY), 14, 17, 'upload/yonghu_touxiang7.jpg', '姓名7', '答疑很及时，群里问的问题当晚就回了。', NULL);

-- 统计确认
SELECT '线上课程' AS t, COUNT(*) AS c FROM kechengxinxi UNION ALL SELECT '线下课程', COUNT(*) FROM xianxiakecheng UNION ALL SELECT '线上分类', COUNT(*) FROM kechengfenlei UNION ALL SELECT '线下分类', COUNT(*) FROM xianxiakechengfenlei UNION ALL SELECT '订单', COUNT(*) FROM goumaixinxi UNION ALL SELECT '课件', COUNT(*) FROM kechengwenjian UNION ALL SELECT '公告', COUNT(*) FROM news UNION ALL SELECT '论坛', COUNT(*) FROM forum UNION ALL SELECT '收藏', COUNT(*) FROM storeup UNION ALL SELECT '评论', COUNT(*) FROM discussgoumaixinxi;