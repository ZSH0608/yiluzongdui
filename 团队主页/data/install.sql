-- ============================================================
-- 文件名 : install.sql
-- 功能   : 一路纵队团队主页 数据库初始化脚本（17 张表 + 种子数据）
-- 团队   : 一路纵队
-- 日期   : 2026-10-03
-- 版本   : v2.0
-- 说明   : 建库 + 建表 + 初始化数据。各表数据来源见《数据来源说明.md》
-- ============================================================

CREATE DATABASE IF NOT EXISTS `yilu_team` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `yilu_team`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================
-- 表 1：admin 管理员表
-- ============================================================
CREATE TABLE IF NOT EXISTS `admin` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(50) NOT NULL COMMENT '登录名',
  `password` VARCHAR(255) NOT NULL COMMENT '密码(password_hash)',
  `real_name` VARCHAR(50) DEFAULT '' COMMENT '真实姓名',
  `role` TINYINT DEFAULT 1 COMMENT '1超级管理员 2编辑',
  `status` TINYINT DEFAULT 1 COMMENT '1启用 0禁用',
  `last_login` DATETIME DEFAULT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';

-- ============================================================
-- 表 2：team 团队信息表
-- ============================================================
CREATE TABLE IF NOT EXISTS `team` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `team_name` VARCHAR(50) NOT NULL COMMENT '队名',
  `slogan` VARCHAR(200) DEFAULT '' COMMENT '口号',
  `logo` VARCHAR(255) DEFAULT '' COMMENT 'Logo路径',
  `description` TEXT COMMENT '团队简介',
  `founded_at` DATE DEFAULT NULL COMMENT '成立日期',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='团队信息表';

-- ============================================================
-- 表 3：member 团队成员表
-- ============================================================
CREATE TABLE IF NOT EXISTS `member` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `team_id` INT NOT NULL DEFAULT 1 COMMENT '所属团队',
  `name` VARCHAR(50) NOT NULL COMMENT '姓名',
  `student_id` VARCHAR(20) DEFAULT '' COMMENT '学号',
  `role` VARCHAR(50) DEFAULT '队员' COMMENT '队内职务',
  `avatar` VARCHAR(255) DEFAULT '' COMMENT '头像路径',
  `intro` TEXT COMMENT '个人简介',
  `email` VARCHAR(100) DEFAULT '',
  `github` VARCHAR(255) DEFAULT '',
  `order_no` INT DEFAULT 0 COMMENT '排序',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_team` (`team_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='团队成员表';

-- ============================================================
-- 表 4：nation 参赛球队表
-- ============================================================
CREATE TABLE IF NOT EXISTS `nation` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name_cn` VARCHAR(50) NOT NULL COMMENT '中文名',
  `name_en` VARCHAR(50) NOT NULL COMMENT '英文名',
  `flag` VARCHAR(255) DEFAULT '' COMMENT '国旗图片',
  `group_id` INT DEFAULT NULL COMMENT '所属小组',
  `confederation` VARCHAR(50) DEFAULT '' COMMENT '所属大洲',
  `fifa_rank` INT DEFAULT NULL COMMENT '国际足联排名',
  `coach` VARCHAR(50) DEFAULT '' COMMENT '主教练',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_group` (`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='参赛球队表';

-- ============================================================
-- 表 5：player 球员表
-- ============================================================
CREATE TABLE IF NOT EXISTS `player` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nation_id` INT NOT NULL COMMENT '所属球队',
  `name` VARCHAR(50) NOT NULL COMMENT '姓名',
  `number` VARCHAR(10) DEFAULT NULL COMMENT '球衣号码',
  `position` VARCHAR(20) DEFAULT '' COMMENT '位置',
  `age` TINYINT DEFAULT NULL COMMENT '年龄',
  `height` VARCHAR(10) DEFAULT '' COMMENT '身高',
  `club` VARCHAR(100) DEFAULT '' COMMENT '所属俱乐部',
  `market_value` DECIMAL(12,2) DEFAULT NULL COMMENT '市场身价(万欧元)',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_nation` (`nation_id`),
  KEY `idx_market` (`market_value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='球员表';

-- ============================================================
-- 表 6：match_group 小组表
-- ============================================================
CREATE TABLE IF NOT EXISTS `match_group` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `group_name` VARCHAR(5) NOT NULL COMMENT '组名(A~L)',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='小组表';

-- ============================================================
-- 表 7：match 比赛表
-- ============================================================
CREATE TABLE IF NOT EXISTS `match` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `group_id` INT DEFAULT NULL COMMENT '小组(淘汰赛为空)',
  `stage` VARCHAR(20) NOT NULL COMMENT '阶段',
  `home_nation_id` INT NOT NULL COMMENT '主队',
  `away_nation_id` INT NOT NULL COMMENT '客队',
  `home_score` INT DEFAULT 0 COMMENT '主队比分',
  `away_score` INT DEFAULT 0 COMMENT '客队比分',
  `match_time` DATETIME DEFAULT NULL COMMENT '比赛时间',
  `venue` VARCHAR(100) DEFAULT '' COMMENT '场馆',
  `status` TINYINT DEFAULT 0 COMMENT '0未开赛 1进行中 2已结束',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_stage` (`stage`),
  KEY `idx_group` (`group_id`),
  KEY `idx_home` (`home_nation_id`),
  KEY `idx_away` (`away_nation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='比赛表';

-- ============================================================
-- 表 8：standing 积分榜表
-- ============================================================
CREATE TABLE IF NOT EXISTS `standing` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `group_id` INT NOT NULL COMMENT '小组',
  `nation_id` INT NOT NULL COMMENT '球队',
  `played` INT DEFAULT 0 COMMENT '已赛',
  `win` INT DEFAULT 0 COMMENT '胜',
  `draw` INT DEFAULT 0 COMMENT '平',
  `loss` INT DEFAULT 0 COMMENT '负',
  `goals_for` INT DEFAULT 0 COMMENT '进球',
  `goals_against` INT DEFAULT 0 COMMENT '失球',
  `goal_diff` INT DEFAULT 0 COMMENT '净胜球',
  `points` INT DEFAULT 0 COMMENT '积分',
  PRIMARY KEY (`id`),
  KEY `idx_group` (`group_id`),
  KEY `idx_nation` (`nation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='积分榜表';

-- ============================================================
-- 表 9：goal 进球记录表（射手榜）
-- ============================================================
CREATE TABLE IF NOT EXISTS `goal` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `match_id` INT NOT NULL COMMENT '比赛',
  `player_id` INT NOT NULL COMMENT '进球球员',
  `nation_id` INT NOT NULL COMMENT '所属球队',
  `minute` INT DEFAULT NULL COMMENT '进球分钟',
  `goal_type` VARCHAR(20) DEFAULT '运动战' COMMENT '进球方式',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_player` (`player_id`),
  KEY `idx_match` (`match_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='进球记录表';

-- ============================================================
-- 表 10：news 资讯表
-- ============================================================
CREATE TABLE IF NOT EXISTS `news` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(200) NOT NULL,
  `content` TEXT,
  `category` VARCHAR(20) DEFAULT '赛事' COMMENT '分类',
  `author_id` INT DEFAULT NULL COMMENT '发布者',
  `cover` VARCHAR(255) DEFAULT '' COMMENT '封面图',
  `publish_time` DATETIME DEFAULT NULL COMMENT '发布时间',
  `status` TINYINT DEFAULT 0 COMMENT '0草稿 1发布',
  `view_count` INT DEFAULT 0 COMMENT '浏览量',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='资讯表';

-- ============================================================
-- 表 11：message 留言表
-- ============================================================
CREATE TABLE IF NOT EXISTS `message` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nickname` VARCHAR(50) NOT NULL COMMENT '昵称',
  `email` VARCHAR(100) DEFAULT '',
  `content` TEXT COMMENT '留言内容',
  `status` TINYINT DEFAULT 0 COMMENT '0待审核 1通过 2驳回',
  `reply` TEXT COMMENT '管理员回复',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='留言表';

-- ============================================================
-- 表 12：comment 评论表
-- ============================================================
CREATE TABLE IF NOT EXISTS `comment` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `news_id` INT NOT NULL COMMENT '所属资讯',
  `user_name` VARCHAR(50) DEFAULT '匿名',
  `content` VARCHAR(500) NOT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_news` (`news_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论表';

-- ============================================================
-- 表 13：resource 作业下载资源表
-- ============================================================
CREATE TABLE IF NOT EXISTS `resource` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(200) NOT NULL,
  `type` TINYINT DEFAULT 1 COMMENT '1团队作业 2个人作业',
  `owner` VARCHAR(50) DEFAULT '',
  `file_path` VARCHAR(255) DEFAULT '' COMMENT '文件路径',
  `upload_time` DATETIME DEFAULT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业下载资源表';

-- ============================================================
-- 表 14：player_commercial 球员商业价值表
-- ============================================================
CREATE TABLE IF NOT EXISTS `player_commercial` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `player_id` INT NOT NULL COMMENT '球员',
  `off_field_income` DECIMAL(12,2) DEFAULT NULL COMMENT '场外收入(万美元)',
  `marketability_score` DECIMAL(5,2) DEFAULT NULL COMMENT '市场价值评分(0-100)',
  `social_followers` BIGINT DEFAULT NULL COMMENT '社媒粉丝数(万)',
  `source` VARCHAR(200) DEFAULT '' COMMENT '数据来源',
  `stat_year` INT DEFAULT 2026 COMMENT '统计年份',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_player` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='球员商业价值表';

-- ============================================================
-- 表 15：heat_record 讨论度记录表
-- ============================================================
CREATE TABLE IF NOT EXISTS `heat_record` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `player_id` INT NOT NULL COMMENT '球员',
  `nation_id` INT NOT NULL COMMENT '球队',
  `stat_date` DATE NOT NULL COMMENT '统计日期',
  `china_heat` DECIMAL(5,2) DEFAULT NULL COMMENT '中国热度指数',
  `global_heat` DECIMAL(5,2) DEFAULT NULL COMMENT '全球热度指数',
  `weibo_count` INT DEFAULT 0 COMMENT '微博热搜次数',
  `douyin_count` INT DEFAULT 0 COMMENT '抖音热榜次数',
  `google_trends` DECIMAL(8,2) DEFAULT NULL COMMENT 'Google Trends值',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_player` (`player_id`),
  KEY `idx_date` (`stat_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='讨论度记录表';

-- ============================================================
-- 表 16：betting_odds 竞彩赔率快照表
-- ============================================================
CREATE TABLE IF NOT EXISTS `betting_odds` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `match_id` INT NOT NULL COMMENT '比赛',
  `play_type` VARCHAR(10) NOT NULL COMMENT '玩法',
  `home_odds` DECIMAL(8,3) DEFAULT NULL,
  `draw_odds` DECIMAL(8,3) DEFAULT NULL,
  `away_odds` DECIMAL(8,3) DEFAULT NULL,
  `goal_line` VARCHAR(10) DEFAULT '' COMMENT '让球数',
  `support_home` DECIMAL(5,2) DEFAULT NULL COMMENT '主胜支持率%',
  `support_draw` DECIMAL(5,2) DEFAULT NULL,
  `support_away` DECIMAL(5,2) DEFAULT NULL,
  `snapshot_time` DATETIME DEFAULT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_match` (`match_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='竞彩赔率快照表';

-- ============================================================
-- 表 17：sponsor 赞助商表
-- ============================================================
CREATE TABLE IF NOT EXISTS `sponsor` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `tier` TINYINT DEFAULT 1 COMMENT '1合作伙伴 2世界杯赞助商 3区域支持商',
  `country` VARCHAR(50) DEFAULT '',
  `industry` VARCHAR(50) DEFAULT '',
  `amount_range` VARCHAR(50) DEFAULT '',
  `contract_period` VARCHAR(50) DEFAULT '',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_tier` (`tier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='赞助商表';

-- ============================================================
-- 种子数据（手工部分）
-- ============================================================

-- 表1 admin：默认管理员 admin / admin123（登录后请修改密码）
INSERT INTO `admin` (`id`,`username`,`password`,`real_name`,`role`,`status`,`created_at`) VALUES
(1,'admin','$2y$12$tnUYfZ0r7d4CTx7kGkuhVOTf8JWWejC3VcKkVsrLrHoykYQEistTq','管理员',1,1,NOW());

-- 表2 team：团队信息
INSERT INTO `team` (`id`,`team_name`,`slogan`,`logo`,`description`,`founded_at`,`created_at`) VALUES
(1,'一路纵队','团结协作，一路向前','','南开大学《互联网数据库开发》课程设计团队。团队 5 人，分工完成 2026 世界杯主题团队主页的前后端开发、数据库设计与文档编写。','2026-09-01',NOW());

-- 表3 member：团队成员（占位数据，需替换为真实姓名/学号）
INSERT INTO `member` (`id`,`team_id`,`name`,`student_id`,`role`,`avatar`,`intro`,`email`,`github`,`order_no`,`created_at`) VALUES
(1,1,'队长（占位）','学号待填','队长','','负责项目统筹、需求文档与技术方案','','',1,NOW()),
(2,1,'队员甲（占位）','学号待填','队员','','负责前端页面与交互','','',2,NOW()),
(3,1,'队员乙（占位）','学号待填','队员','','负责后端 MVC 与数据库','','',3,NOW()),
(4,1,'阳雨洁','2412806','队员','','负责资讯页面的视觉与交互优化，设计错落式资讯卡片、世界杯主题横幅和悬停动效。接入球队国旗与球员图片，完善资讯分类对应的视觉素材展示。参与优化响应式布局，并加入足球场地示意与赛事主题装饰。','','https://github.com/UstinianLibra',4,NOW()),
(5,1,'队员丁（占位）','学号待填','队员','','负责文档与测试','','',5,NOW());

-- 表10 news：资讯（基于真实比赛结果编写的示例资讯）
INSERT INTO `news` (`id`,`title`,`content`,`category`,`author_id`,`cover`,`publish_time`,`status`,`view_count`,`created_at`) VALUES
(1,'西班牙 1-0 阿根廷，夺得 2026 世界杯冠军','在 2026 世界杯决赛中，西班牙凭借唯一进球 1-0 战胜阿根廷，捧起大力神杯。这是西班牙队史又一次世界杯冠军，也是本届 48 队赛制下笑到最后的球队。','赛事',1,'','2026-07-20 10:00:00',1,1280,NOW()),
(2,'姆巴佩 10 球荣膺世界杯金靴','法国前锋姆巴佩以 10 粒进球斩获 2026 世界杯金靴奖，梅西以 8 球紧随其后，哈兰德与贝林厄姆各入 7 球并列第三。','球星',1,'','2026-07-20 09:00:00',1,956,NOW()),
(3,'2026 世界杯圆满落幕：48 队 104 场比赛创历史','本届世界杯首次扩军至 48 队，共进行 104 场比赛，规模创历史之最。美加墨三国联合承办，西班牙最终夺冠。','赛事',1,'','2026-07-21 08:00:00',1,812,NOW()),
(4,'梅西 8 球率阿根廷杀入决赛，憾负西班牙','阿根廷队长梅西本届贡献 8 粒进球，带领球队一路杀入决赛，最终 0-1 不敌西班牙，与冠军擦肩而过。','球星',1,'','2026-07-20 11:00:00',1,745,NOW()),
(5,'数据盘点：本届世界杯场均进球 2.96 个','104 场比赛共产生 308 粒进球，场均 2.96 球。西班牙、阿根廷、法国等传统强队表现稳健，多支新军带来惊喜。','球队',1,'','2026-07-21 09:30:00',1,534,NOW());

-- 表11 message：留言（示例，含待审核/通过/回复）
INSERT INTO `message` (`id`,`nickname`,`email`,`content`,`status`,`reply`,`created_at`) VALUES
(1,'球迷小王','wang@example.com','这个网站做得真不错，世界杯数据很全！',1,'谢谢支持，我们会持续完善！','2026-07-22 10:00:00'),
(2,'羽球爱好者','badminton@example.com','积分榜和射手榜一目了然，赞一个！',1,NULL,'2026-07-22 11:00:00'),
(3,'路人甲','a@example.com','请问射手榜能看完整 TOP50 吗？',1,'可以的，射手榜页面点击"查看完整榜单"即可。','2026-07-22 12:00:00'),
(4,'测试用户','test@example.com','这是一条待审核的留言',0,NULL,'2026-07-22 13:00:00'),
(5,'匿名','','希望增加淘汰赛对阵图，很期待！',1,NULL,'2026-07-22 14:00:00'),
(6,'垃圾号','spam@example.com','低价代开发票，联系xxx',2,NULL,'2026-07-22 15:00:00');

-- 表12 comment：评论（示例）
INSERT INTO `comment` (`id`,`news_id`,`user_name`,`content`,`created_at`) VALUES
(1,1,'足球迷','西班牙这届确实稳，夺冠实至名归！','2026-07-20 12:00:00'),
(2,1,'梅西粉','阿根廷可惜了，梅西再拿一个冠军就完美了。','2026-07-20 12:30:00'),
(3,2,'法国队球迷','姆巴佩实至名归，未来可期！','2026-07-20 13:00:00'),
(4,3,'老球迷','48 队赛制确实热闹，就是赛程长了点。','2026-07-21 10:00:00');

-- 表13 resource：作业下载（团队作业6份 + 个人作业3份，路径为占位，上传后替换）
INSERT INTO `resource` (`id`,`title`,`type`,`owner`,`file_path`,`upload_time`,`created_at`) VALUES
(1,'一路纵队_需求文档',1,'一路纵队','/data/team/一路纵队_需求文档.pdf','2026-11-25 10:00:00',NOW()),
(2,'一路纵队_设计文档',1,'一路纵队','/data/team/一路纵队_设计文档.pdf','2026-11-25 10:00:00',NOW()),
(3,'一路纵队_实现文档',1,'一路纵队','/data/team/一路纵队_实现文档.pdf','2026-11-25 10:00:00',NOW()),
(4,'一路纵队_用户手册',1,'一路纵队','/data/team/一路纵队_用户手册.pdf','2026-11-25 10:00:00',NOW()),
(5,'一路纵队_部署文档',1,'一路纵队','/data/team/一路纵队_部署文档.pdf','2026-11-25 10:00:00',NOW()),
(6,'一路纵队_项目展示',1,'一路纵队','/data/team/一路纵队_项目展示.pdf','2026-11-25 10:00:00',NOW()),
(7,'个人作业1_Web前端初探',2,'个人','/data/personal/个人作业1_Web前端初探.pdf','2026-10-20 10:00:00',NOW()),
(8,'个人作业2_前后台模板',2,'个人','/data/personal/个人作业2_前后台模板.pdf','2026-10-20 10:00:00',NOW()),
(9,'个人作业3_WordPress',2,'个人','/data/personal/个人作业3_WordPress.pdf','2026-10-20 10:00:00',NOW());

-- 表17 sponsor：赞助商（数据来源 Brand Finance 2026 世界杯赞助报告 + FIFA 官方名单）
INSERT INTO `sponsor` (`id`,`name`,`tier`,`country`,`industry`,`amount_range`,`contract_period`,`created_at`) VALUES
(1,'阿迪达斯 Adidas',1,'德国','体育用品','约2亿美元/4年','2024-2027',NOW()),
(2,'可口可乐 Coca-Cola',1,'美国','饮料','约2亿美元/4年','2024-2027',NOW()),
(3,'现代起亚 Hyundai-Kia',1,'韩国','汽车','约2亿美元/4年','2024-2027',NOW()),
(4,'沙特阿美 Aramco',1,'沙特阿拉伯','能源','约2亿美元/4年','2024-2027',NOW()),
(5,'联想 Lenovo',1,'中国','科技','约2亿美元/4年','2024-2027',NOW()),
(6,'卡塔尔航空 Qatar Airways',1,'卡塔尔','航空','约2亿美元/4年','2024-2027',NOW()),
(7,'Visa',1,'美国','金融支付','约2亿美元/4年','2024-2027',NOW()),
(8,'美国银行 Bank of America',2,'美国','金融','约1亿美元/4年','2024-2027',NOW()),
(9,'百威英博 AB InBev',2,'比利时','啤酒','约1亿美元/4年','2024-2027',NOW()),
(10,'乐事 Lay''s',2,'美国','食品','约1亿美元/4年','2024-2027',NOW()),
(11,'海信 Hisense',2,'中国','家电','约1亿美元/4年','2024-2027',NOW()),
(12,'麦当劳 McDonald''s',2,'美国','餐饮','约1亿美元/4年','2024-2027',NOW()),
(13,'蒙牛 Mengniu',2,'中国','乳制品','约1亿美元/4年','2024-2027',NOW()),
(14,'联合利华 Unilever',2,'英国/荷兰','快消','约1亿美元/4年','2024-2027',NOW()),
(15,'Verizon',2,'美国','电信','约1亿美元/4年','2024-2027',NOW()),
(16,'爱彼迎 Airbnb',3,'美国','旅游住宿','约5000万美元/4年','2024-2027',NOW()),
(17,'美国航空 American Airlines',3,'美国','航空','约5000万美元/4年','2024-2027',NOW()),
(18,'帝亚吉欧 Diageo',3,'英国','酒类','约5000万美元/4年','2024-2027',NOW()),
(19,'DoorDash',3,'美国','外卖','约5000万美元/4年','2024-2027',NOW()),
(20,'Kraken',3,'美国','加密货币','约5000万美元/4年','2024-2027',NOW());

-- 表14 player_commercial：球员商业价值（数据来源 Forbes/Sportico/SportsPro，手工整理）
INSERT INTO `player_commercial` (`id`,`player_id`,`off_field_income`,`marketability_score`,`social_followers`,`source`,`stat_year`,`created_at`) VALUES
(1,842,3000.00,94.00,12000,'Sportico/SportsPro',2026,NOW()),
(2,946,7000.00,95.00,50000,'Sportico/SportsPro',2026,NOW()),
(3,919,2000.00,88.00,6000,'Sportico/SportsPro',2026,NOW()),
(4,1154,1500.00,85.00,4000,'Sportico/SportsPro',2026,NOW()),
(5,1153,800.00,78.00,3000,'Sportico/SportsPro',2026,NOW()),
(6,749,500.00,72.00,1500,'Sportico/SportsPro',2026,NOW()),
(7,839,900.00,76.00,2000,'Sportico/SportsPro',2026,NOW()),
(8,215,2500.00,86.00,4500,'Sportico/SportsPro',2026,NOW()),
(9,747,1200.00,90.00,5000,'Sportico/SportsPro',2026,NOW()),
(10,1047,6500.00,92.00,64000,'Sportico/SportsPro',2026,NOW());

-- ============================================================
-- 以下为自动生成的赛事/热度/赔率数据（追加）
-- ============================================================
-- 表15 heat_record 讨论度（占位/模拟数据，真实值需运行采集脚本）
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-06-11',45,35,0,2,26.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-06-16',44,42,5,0,35.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-06-21',58,61,0,4,48.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-06-26',53,50,0,1,38.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-07-01',67,56,4,1,46.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-07-06',75,79,3,1,63.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-07-11',80,76,0,1,62.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-07-16',83,84,2,1,65.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (842,33,'2026-07-19',95,90,0,0,72.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-06-11',39,46,2,4,35.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-06-16',56,42,5,3,34.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-06-21',51,59,0,4,46.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-06-26',69,64,4,1,53.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-07-01',63,60,5,1,51.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-07-06',72,67,1,0,53.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-07-11',78,85,5,2,66.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-07-16',85,88,1,2,72.4,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (946,37,'2026-07-19',96,85,4,1,69.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-06-11',52,45,1,3,36.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-06-16',51,61,1,2,51.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-06-21',65,51,1,0,43.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-06-26',64,68,2,0,52.4,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-07-01',74,72,1,3,57.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-07-06',81,82,1,2,63.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-07-11',80,91,4,2,74.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-07-16',92,93,4,3,73.4,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (919,36,'2026-07-19',92,90,4,3,69.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-06-11',56,42,0,1,35.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-06-16',52,60,4,0,48.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-06-21',62,67,4,2,54.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-06-26',75,59,5,0,49.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-07-01',76,73,5,2,55.4,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-07-06',78,84,1,3,64.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-07-11',91,85,4,1,69.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-07-16',87,92,5,4,74.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1154,45,'2026-07-19',95,93,2,1,75.4,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-06-11',59,60,0,4,47.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-06-16',60,50,0,2,43.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-06-21',71,65,1,0,50.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-06-26',74,64,0,3,54.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-07-01',72,85,1,1,70.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-07-06',84,91,1,2,73.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-07-11',96,93,1,4,77.4,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-07-16',100,92,5,2,73.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (747,29,'2026-07-19',100,100,3,4,80.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-06-11',51,54,1,0,42.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-06-16',56,71,4,1,57.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-06-21',65,59,0,0,45.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-06-26',69,66,2,0,53.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-07-01',77,79,5,3,61.2,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-07-06',88,81,5,4,65.8,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-07-11',93,90,3,3,70.0,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-07-16',93,92,5,3,72.6,NOW());
INSERT INTO `heat_record` (`player_id`,`nation_id`,`stat_date`,`china_heat`,`global_heat`,`weibo_count`,`douyin_count`,`google_trends`,`created_at`) VALUES (1047,41,'2026-07-19',100,100,3,0,82.0,NOW());

-- 表16 betting_odds 竞彩赔率（占位/模拟数据，真实值需运行体彩采集脚本）
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (104,'had',2.40,3.10,2.90,'',39.8,31.46,25.91,'2026-07-18 12:00:00',NOW());
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (104,'hhad',2.40,3.10,2.90,'',40.92,33.01,26.64,'2026-07-18 12:00:00',NOW());
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (104,'crs',2.40,3.10,2.90,'',32.87,30.36,27.1,'2026-07-18 12:00:00',NOW());
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (104,'ttg',2.40,3.10,2.90,'',32.75,29.63,38.12,'2026-07-18 12:00:00',NOW());
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (104,'hafu',2.40,3.10,2.90,'',31.13,33.08,37.84,'2026-07-18 12:00:00',NOW());
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (1,'had',1.7,3.32,3.35,'',30.3,21.4,35.07,'2026-06-10 12:00:00',NOW());
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (2,'had',1.97,3.13,3.2,'',47.29,33.54,23.29,'2026-06-10 12:00:00',NOW());
INSERT INTO `betting_odds` (`match_id`,`play_type`,`home_odds`,`draw_odds`,`away_odds`,`goal_line`,`support_home`,`support_draw`,`support_away`,`snapshot_time`,`created_at`) VALUES (3,'had',1.5,3.11,4.32,'',45.7,24.28,33.93,'2026-06-10 12:00:00',NOW());
-- ============================================================
-- 种子数据：2026 世界杯赛事数据（自动生成）
-- 数据来源: https://github.com/mominullptr/FIFA-World-Cup-2026-Dataset
-- ============================================================

-- 表6 match_group 小组（A~L）
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (1,'A',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (2,'B',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (3,'C',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (4,'D',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (5,'E',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (6,'F',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (7,'G',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (8,'H',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (9,'I',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (10,'J',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (11,'K',NOW());
INSERT INTO `match_group` (`id`,`group_name`,`created_at`) VALUES (12,'L',NOW());

-- 表4 nation 球队（48 队）
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (1,'墨西哥','Mexico','',1,'CONCACAF',14,'Javier Aguirre',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (2,'南非','South Africa','',1,'CAF',60,'Hugo Broos',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (3,'韩国','South Korea','',1,'AFC',22,'Hong Myung-bo',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (4,'捷克','Czechia','',1,'UEFA',40,'Miroslav Koubek',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (5,'加拿大','Canada','',2,'CONCACAF',33,'Jesse Marsch',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (6,'波黑','Bosnia and Herzegovina','',2,'UEFA',64,'Sergej Barbarez',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (7,'卡塔尔','Qatar','',2,'AFC',56,'Julen Lopetegui',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (8,'瑞士','Switzerland','',2,'UEFA',19,'Murat Yakin',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (9,'巴西','Brazil','',3,'CONMEBOL',6,'Carlo Ancelotti',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (10,'摩洛哥','Morocco','',3,'CAF',7,'Walid Regragui',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (11,'海地','Haiti','',3,'CONCACAF',83,'Sébastien Migné',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (12,'苏格兰','Scotland','',3,'UEFA',39,'Steve Clarke',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (13,'美国','USA','',4,'CONCACAF',17,'Mauricio Pochettino',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (14,'巴拉圭','Paraguay','',4,'CONMEBOL',54,'Gustavo Alfaro',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (15,'澳大利亚','Australia','',4,'AFC',27,'Tony Popovic',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (16,'土耳其','Türkiye','',4,'UEFA',26,'Vincenzo Montella',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (17,'德国','Germany','',5,'UEFA',10,'Julian Nagelsmann',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (18,'库拉索','Curaçao','',5,'CONCACAF',82,'Dick Advocaat',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (19,'科特迪瓦','Côte d''Ivoire','',5,'CAF',38,'Emerse Faé',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (20,'厄瓜多尔','Ecuador','',5,'CONMEBOL',23,'Sebastián Beccacece',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (21,'荷兰','Netherlands','',6,'UEFA',8,'Ronald Koeman',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (22,'日本','Japan','',6,'AFC',18,'Hajime Moriyasu',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (23,'瑞典','Sweden','',6,'UEFA',25,'Jon Dahl Tomasson',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (24,'突尼斯','Tunisia','',6,'CAF',45,'Hervé Renard',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (25,'比利时','Belgium','',7,'UEFA',9,'Domenico Tedesco',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (26,'埃及','Egypt','',7,'CAF',36,'Hossam Hassan',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (27,'伊朗','IR Iran','',7,'AFC',20,'Amir Ghalenoei',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (28,'新西兰','New Zealand','',7,'OFC',85,'Darren Bazeley',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (29,'西班牙','Spain','',8,'UEFA',2,'Luis de la Fuente',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (30,'佛得角','Cabo Verde','',8,'CAF',67,'Bubista',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (31,'沙特阿拉伯','Saudi Arabia','',8,'AFC',58,'Georgios Donis',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (32,'乌拉圭','Uruguay','',8,'CONMEBOL',16,'Marcelo Bielsa',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (33,'法国','France','',9,'UEFA',3,'Didier Deschamps',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (34,'塞内加尔','Senegal','',9,'CAF',15,'Pape Thiaw',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (35,'伊拉克','Iraq','',9,'AFC',55,'Graham Arnold',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (36,'挪威','Norway','',9,'UEFA',44,'Ståle Solbakken',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (37,'阿根廷','Argentina','',10,'CONMEBOL',1,'Lionel Scaloni',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (38,'阿尔及利亚','Algeria','',10,'CAF',28,'Vladimir Petković',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (39,'奥地利','Austria','',10,'UEFA',24,'Ralf Rangnick',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (40,'约旦','Jordan','',10,'AFC',63,'Jamal Sellami',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (41,'葡萄牙','Portugal','',11,'UEFA',5,'Roberto Martínez',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (42,'刚果民主共和国','Congo DR','',11,'CAF',61,'Sébastien Desabre',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (43,'乌兹别克斯坦','Uzbekistan','',11,'AFC',50,'Fabio Cannavaro',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (44,'哥伦比亚','Colombia','',11,'CONMEBOL',13,'Néstor Lorenzo',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (45,'英格兰','England','',12,'UEFA',4,'Thomas Tuchel',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (46,'克罗地亚','Croatia','',12,'UEFA',11,'Zlatko Dalić',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (47,'加纳','Ghana','',12,'CAF',49,'Carlos Queiroz',NOW());
INSERT INTO `nation` (`id`,`name_cn`,`name_en`,`flag`,`group_id`,`confederation`,`fifa_rank`,`coach`,`created_at`) VALUES (48,'巴拿马','Panama','',12,'CONCACAF',34,'Thomas Christiansen',NOW());

-- 表5 player 球员（1248 人，身价单位万欧元）
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1,1,'José Raúl Rangel',NULL,'门将',26,'190','CD Guadalajara',893.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (2,1,'Jorge Eduardo Sanchez',NULL,'后卫',29,'176','PAOK Saloniki',2462.86,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (3,1,'César Jasib Montes',NULL,'后卫',29,'191','FC Lokomotiv Moscow',1091.26,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (4,1,'Edson Omar Alvarez',NULL,'后卫',29,'180','Fenerbahçe SK',1087.59,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (5,1,'Johan Felipe Vasquez',NULL,'后卫',28,'182','Genoa CFC',1826.54,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (6,1,'Erik Antonio Lira',NULL,'中场',26,'172','CF Cruz Azul',2152.1,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (7,1,'Luis Francisco Romo',NULL,'中场',31,'183','CD Guadalajara',1255.27,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (8,1,'Álvaro Fidalgo',NULL,'中场',29,'175','Real Betis',1069.75,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (9,1,'Raúl Alonso Jimenez',NULL,'前锋',35,'188','Fulham FC',1521.12,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (10,1,'Ernesto Alexis Vega',NULL,'前锋',29,'175','Deportivo Toluca FC',1728.17,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (11,1,'Santiago Tomás Gimenez',NULL,'前锋',25,'180','AC Milan',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (12,1,'Carlos Acevedo',NULL,'门将',30,'185','Club Santos Laguna',1543.2,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (13,1,'Francisco Guillermo Ochoa',NULL,'门将',41,'185','AEL Limassol',1131.45,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (14,1,'Armando Gonzalez',NULL,'前锋',23,'182','CD Guadalajara',840.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (15,1,'Israel Reyes',NULL,'后卫',26,'181','Club América',2480.45,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (16,1,'Julián Andrés Quinones',NULL,'前锋',29,'177','Al Qadsiah FC',1400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (17,1,'Orbelín Pineda',NULL,'中场',30,'169','AEK Athens',1633.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (18,1,'Obed Goméz Vargas',NULL,'中场',21,'175','Atlético De Madrid',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (19,1,'Gilberto Rafael Mora',NULL,'中场',18,'175','Club Tijuana',1930.11,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (20,1,'Mateo Chavez',NULL,'后卫',22,'178','AZ Alkmaar',2366.6,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (21,1,'César Saúl Huerta',NULL,'前锋',26,'171','RSC Anderlecht',951.79,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (22,1,'Guillermo Martinez',NULL,'前锋',31,'191','Pumas UNAM',2467.02,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (23,1,'Jesús Daniel Gallardo',NULL,'后卫',32,'174','Deportivo Toluca FC',2403.33,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (24,1,'Luis Gerardo Chavez',NULL,'中场',30,'178','FC Dynamo Moscow',1997.38,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (25,1,'Roberto Carlos Alvarado',NULL,'前锋',28,'176','CD Guadalajara',1356.76,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (26,1,'Brian Gutierrez',NULL,'中场',23,'178','CD Guadalajara',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (27,2,'Ronwen Hayden Williams',NULL,'门将',34,'184','Mamelodi Sundowns FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (28,2,'Tholo Thabang Matuludi',NULL,'后卫',27,'189','Polokwane City FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (29,2,'Khulumani Ndamane',NULL,'后卫',22,'183','Mamelodi Sundowns FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (30,2,'Teboho Mokoena',NULL,'中场',29,'177','Mamelodi Sundowns FC',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (31,2,'Thalente Wandile Mbatha',NULL,'中场',26,'179','Orlando Pirates FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (32,2,'Aubrey Maphosa Modiba',NULL,'后卫',31,'171','Mamelodi Sundowns FC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (33,2,'Oswin Reagan Appollis',NULL,'前锋',25,'171','Orlando Pirates FC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (34,2,'Tshepang Moremi',NULL,'前锋',26,'169','Orlando Pirates FC',140.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (35,2,'Lyle Brent Foster',NULL,'前锋',26,'185','Burnley FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (36,2,'Relebohile Mofokeng',NULL,'前锋',22,'168','Orlando Pirates FC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (37,2,'Themba Zwane',NULL,'中场',37,'178','Mamelodi Sundowns FC',25.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (38,2,'Thapelo Maseko',NULL,'前锋',23,'178','AEL Limassol',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (39,2,'Sphephelo S''miso Sithole',NULL,'中场',27,'197','CD Tondela',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (40,2,'Mbekezeli Mfanufikile Mbokazi',NULL,'后卫',21,'177','Chicago Fire FC',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (41,2,'Iqraam Rayners',NULL,'前锋',31,'174','Mamelodi Sundowns FC',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (42,2,'Sipho Justin Chaine',NULL,'门将',30,'186','Orlando Pirates FC',160.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (43,2,'Sekotori Evidence Makgopa',NULL,'前锋',26,'183','Orlando Pirates FC',140.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (44,2,'Samukele Alucious Kabini',NULL,'后卫',22,'179','Molde FK',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (45,2,'Nkosinathi Emmanuel Sibisi',NULL,'后卫',31,'172','Orlando Pirates FC',160.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (46,2,'Khuliso Johnson Mudau',NULL,'后卫',31,'179','Mamelodi Sundowns FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (47,2,'Ime Daniel Okon',NULL,'后卫',22,'187','Hannover 96',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (48,2,'Stuart Ricardo Goss',NULL,'门将',32,'181','Siwelele FC',35.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (49,2,'Jayden Oswin Adams',NULL,'中场',25,'177','Mamelodi Sundowns FC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (50,2,'Olwethu Mpilwenhle Makhanya',NULL,'后卫',22,'185','Philadelphia Union',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (51,2,'Kamogelo Michael Sebelebele',NULL,'前锋',24,'166','Orlando Pirates FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (52,2,'Bradley Paul Cross',NULL,'后卫',25,'175','Kaizer Chiefs FC',55.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (53,3,'Seunggyu Kim',NULL,'门将',36,'187','FC Tokyo',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (54,3,'Hanbeom Lee',NULL,'后卫',24,'188','FC Midtjylland',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (55,3,'Gihyuk Lee',NULL,'中场',26,'184','Gangwon FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (56,3,'Minjae Kim',NULL,'后卫',30,'190','FC Bayern München',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (57,3,'Taehyeon Kim',NULL,'后卫',26,'186','Kashima Antlers',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (58,3,'Inbeom Hwang',NULL,'中场',30,'177','Feyenoord Rotterdam',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (59,3,'Heung Min Son',NULL,'前锋',34,'183','LAFC',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (60,3,'Seungho Paik',NULL,'中场',29,'182','Birmingham City FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (61,3,'Guesung Cho',NULL,'前锋',28,'188','FC Midtjylland',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (62,3,'Jae Sung Lee',NULL,'中场',34,'180','1. FSV Mainz 05',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (63,3,'Hee Chan Hwang',NULL,'中场',30,'177','Wolverhampton Wanderers FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (64,3,'Bumkeun Song',NULL,'门将',29,'196','Jeonbuk Hyundai Motors FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (65,3,'Taeseok Lee',NULL,'后卫',24,'174','FK Austria Wien',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (66,3,'Wije Cho',NULL,'后卫',25,'190','Jeonbuk Hyundai Motors FC',55.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (67,3,'Moonhwan Kim',NULL,'后卫',31,'173','Daejeon Hana Citizen FC',75.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (68,3,'Jinseob Park',NULL,'后卫',31,'183','Zhejiang FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (69,3,'Junho Bae',NULL,'中场',23,'180','Stoke City FC',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (70,3,'Hyeongyu Oh',NULL,'前锋',25,'183','Be ş ikta ş  JK',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (71,3,'Kangin Lee',NULL,'中场',25,'174','Paris Saint-Germain',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (72,3,'Hyunjun Yang',NULL,'中场',24,'179','Celtic FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (73,3,'Hyeonwoo Jo',NULL,'门将',35,'189','Ulsan HD',65.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (74,3,'Youngwoo Seol',NULL,'后卫',28,'180','FK Crvena Zvezda',650.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (75,3,'Jens Castrop',NULL,'后卫',23,'178','Borussia Mönchengladbach',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (76,3,'Jingyu Kim',NULL,'中场',29,'177','Jeonbuk Hyundai Motors FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (77,3,'Jisung Eom',NULL,'中场',24,'177','Swansea City AFC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (78,3,'Donggyeong Lee',NULL,'中场',29,'175','Ulsan HD',160.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (79,4,'Mat ě j Kovar',NULL,'门将',26,'196','PSV Eindhoven',374.59,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (80,4,'David Zima',NULL,'后卫',26,'190','SK Slavia Praha',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (81,4,'Tomáš Holes',NULL,'后卫',33,'180','SK Slavia Praha',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (82,4,'Robin Hranac',NULL,'后卫',26,'189','TSG Hoffenheim',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (83,4,'Vladimír Coufal',NULL,'后卫',34,'175','TSG Hoffenheim',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (84,4,'ě pán Chaloupek',NULL,'后卫',23,'188','SK Slavia Praha',833.33,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (85,4,'Ladislav Krejci',NULL,'后卫',27,'191','Wolverhampton Wanderers FC',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (86,4,'Vladimír Darida',NULL,'中场',36,'172','FC Hradec Králové',37.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (87,4,'Adam Hlozek',NULL,'前锋',24,'188','TSG Hoffenheim',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (88,4,'Patrik Schick',NULL,'前锋',30,'191','Bayer 04 Leverkusen',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (89,4,'Jan Kuchta',NULL,'前锋',29,'185','AC Sparta Praha',270.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (90,4,'Lukáš Cerv',NULL,'中场',25,'182','FC Viktoria Plze ň',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (91,4,'Mojmír Chytil',NULL,'前锋',27,'187','SK Slavia Praha',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (92,4,'David Jurasek',NULL,'后卫',26,'183','SK Slavia Praha',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (93,4,'Pavel Sulc',NULL,'前锋',26,'177','Olympique Lyonnais',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (94,4,'Jind ř ich Stanek',NULL,'门将',30,'192','SK Slavia Praha',688.76,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (95,4,'Lukáš Provod',NULL,'中场',30,'191','SK Slavia Praha',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (96,4,'Michal Sadilek',NULL,'中场',27,'169','SK Slavia Praha',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (97,4,'Tomáš Chory',NULL,'前锋',31,'199','SK Slavia Praha',270.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (98,4,'Jaroslav Zeleny',NULL,'后卫',34,'190','AC Sparta Praha',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (99,4,'David Doudera',NULL,'后卫',28,'175','SK Slavia Praha',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (100,4,'Tomáš Soucek',NULL,'中场',31,'192','West Ham United FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (101,4,'Lukáš Hornicek',NULL,'门将',24,'198','SC Braga',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (102,4,'Alexandr Sojka',NULL,'中场',23,'188','FC Viktoria Plze ň',230.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (103,4,'Hugo Sochurek',NULL,'中场',18,'183','AC Sparta Praha',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (104,4,'Denis Visinsky',NULL,'前锋',23,'178','FC Viktoria Plze ň',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (105,5,'Dayne Tristan St. Clair',NULL,'门将',29,'191','Inter Miami CF',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (106,5,'Alistair William Johnston',NULL,'后卫',28,'180','Celtic FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (107,5,'Alfie Charles Jones',NULL,'后卫',29,'191','Middlesbrough FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (108,5,'Luc De Fougerolles',NULL,'后卫',21,'183','FCV Dender EH',427.48,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (109,5,'Joel Robert Waterman',NULL,'后卫',30,'185','Chicago Fire FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (110,5,'Mathieu Choiniere',NULL,'中场',27,'173','LAFC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (111,5,'Stephen Eustaquio',NULL,'中场',30,'175','LAFC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (112,5,'Ismaël Kenneth Jordan Kone',NULL,'中场',24,'188','US Sassuolo',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (113,5,'Cyle Christopher Larin',NULL,'前锋',31,'188','Southampton FC',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (114,5,'Jonathan Christian David',NULL,'前锋',26,'175','Juventus FC',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (115,5,'Liam Alan Millar',NULL,'中场',27,'176','Hull City FC',170.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (116,5,'Tanitoluwa Oluwatimilehin Oluwaseyi',NULL,'前锋',26,'187','Villarreal CF',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (117,5,'Derek Austin Cornelius',NULL,'后卫',29,'186','Rangers FC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (118,5,'Jacob Everett Shaffelburg',NULL,'中场',27,'181','LAFC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (119,5,'Moïse Bombito Bombito',NULL,'后卫',26,'190','OGC Nice',1160.87,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (120,5,'Maxime Crepeau',NULL,'门将',32,'185','Orlando City SC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (121,5,'Tajon Trevor Buchanan',NULL,'前锋',27,'183','Villarreal CF',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (122,5,'Owen Olamidayo Goodman',NULL,'门将',23,'193','Barnsley',55.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (123,5,'Alphonso Boyle Davies',NULL,'后卫',26,'183','FC Bayern München',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (124,5,'Ali Ahmed',NULL,'前锋',26,'180','Norwich City FC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (125,5,'Jonathan Osorio',NULL,'中场',34,'175','Toronto FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (126,5,'Richmond Mamah Laryea',NULL,'后卫',31,'175','Toronto FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (127,5,'Niko Kristian Sigur',NULL,'后卫',23,'178','HNK Hajduk Split',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (128,5,'Promise Oluwatobi Emmanuel David',NULL,'前锋',25,'195','Royale Union Saint-Gilloise',1700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (129,5,'Nathan-Dylan Saliba',NULL,'中场',22,'174','RSC Anderlecht',750.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (130,5,'Jayden Nelson',NULL,'前锋',24,'170','Austin FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (131,6,'Nikola Vasilj',NULL,'门将',31,'193','FC St. Pauli',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (132,6,'Nihad Mujakic',NULL,'后卫',28,'189','Gaziantep FK',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (133,6,'Dennis Hadzikadunic',NULL,'后卫',28,'191','UC Sampdoria',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (134,6,'Tarik Muharemovic',NULL,'后卫',23,'192','US Sassuolo',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (135,6,'Sead Kolasinac',NULL,'后卫',33,'183','Atalanta Bergamo',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (136,6,'Benjamin Tahirovic',NULL,'中场',23,'191','Brøndby IF',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (137,6,'Amar Dedic',NULL,'后卫',24,'180','SL Benfica',1600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (138,6,'Armin Gigovic',NULL,'中场',24,'187','BSC Young Boys',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (139,6,'Samed Bazdar',NULL,'前锋',22,'189','Jagiellonia Bia ł ystok',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (140,6,'Ermedin Demirovic',NULL,'前锋',28,'185','VfB Stuttgart',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (141,6,'Edin Dzeko',NULL,'前锋',40,'192','FC Schalke 04',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (142,6,'Mladen Jurkas',NULL,'门将',19,'193','FK Borac Banja Luka',70.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (143,6,'Ivan Basic',NULL,'中场',24,'178','FC Astana',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (144,6,'Ivan Sunjic',NULL,'中场',30,'183','Pafos FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (145,6,'Amar Memic',NULL,'中场',25,'176','FC Viktoria Plze ň',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (146,6,'Amir Hadziahmetovic',NULL,'中场',29,'179','Hull City FC',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (147,6,'Dzenis Burnic',NULL,'中场',28,'182','Karlsruher SC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (148,6,'Nikola Katic',NULL,'后卫',30,'194','FC Schalke 04',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (149,6,'Kerim Alajbegovic',NULL,'前锋',19,'186','FC Red Bull Salzburg',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (150,6,'Esmir Bajraktarevic',NULL,'前锋',21,'175','PSV Eindhoven',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (151,6,'Stjepan Radeljic',NULL,'后卫',29,'201','HNK Rijeka',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (152,6,'Martin Zlomislic',NULL,'门将',28,'189','HNK Rijeka',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (153,6,'Haris Tabakovic',NULL,'前锋',32,'196','Borussia Mönchengladbach',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (154,6,'Arjan Malic',NULL,'后卫',21,'188','SK Sturm Graz',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (155,6,'Jovo Lukic',NULL,'前锋',28,'190','Universitatea Cluj',220.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (156,6,'Ermin Mahmic',NULL,'中场',21,'182','FC Slovan Liberec',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (157,7,'Ibrahim Mahmoud Abunada',NULL,'门将',26,'185','Al Rayyan SC',555.56,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (158,7,'Miguel Pedro',NULL,'后卫',36,'180','Al Sadd SC',598.25,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (159,7,'Michel Lucas',NULL,'后卫',36,'179','Al Wakrah SC',427.91,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (160,7,'Gueye Issa Laye',NULL,'后卫',29,'178','Al Arabi SC',268.01,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (161,7,'Gaber Jassem',NULL,'后卫',24,'181','Al Rayyan SC',500.63,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (162,7,'Hatim Abdulaziz Hatem',NULL,'中场',36,'179','Al Rayyan SC',227.54,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (163,7,'Alaaeldin Ahmed',NULL,'前锋',33,'179','Al Rayyan SC',514.28,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (164,7,'Junior Edmilson',NULL,'前锋',32,'180','Al Duhail SC',252.02,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (165,7,'Mohammed Mohammed Muntari',NULL,'前锋',33,'192','Al Gharafa SC',205.86,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (166,7,'Khalid Hassan Alhaydos',NULL,'前锋',36,'174','Al Sadd SC',301.04,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (167,7,'Hassan Akram',NULL,'前锋',30,'176','Al Sadd SC',330.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (168,7,'Karim Karim Boudiaf',NULL,'中场',36,'190','Al Duhail SC',634.29,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (169,7,'Mohamed Ayoub Aloui',NULL,'后卫',21,'181','Al Gharafa SC',346.2,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (170,7,'Elamin Homam',NULL,'后卫',27,'188','Cultural Leonesa',658.89,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (171,7,'Abdurisag Yusuf Abdurisag',NULL,'前锋',27,'171','Al Wakrah SC',655.46,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (172,7,'KHOUKHIBoualem Boualem',NULL,'后卫',36,'185','Al Sadd SC',403.22,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (173,7,'Mohamed Ahmed Alganehi',NULL,'中场',26,'175','Al Gharafa SC',386.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (174,7,'Hussain Sultan',NULL,'后卫',30,'178','Al Duhail SC',668.71,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (175,7,'Ali Zainelabdeen Almoez',NULL,'前锋',30,'180','Al Duhail SC',456.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (176,7,'Fathy Ahmed Fathy',NULL,'中场',33,'171','Al Arabi SC',213.43,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (177,7,'Zakaria Salah Zakaria',NULL,'门将',27,'186','Al Duhail SC',764.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (178,7,'Aissa Meshaal Barsham',NULL,'门将',28,'180','Al Sadd SC',753.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (179,7,'Omer Assim Madibo',NULL,'中场',30,'168','Al Wakrah SC',725.97,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (180,7,'Mohammad Tahsin',NULL,'前锋',20,'166','Al Duhail SC',280.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (181,7,'Alhussein Alhashmi',NULL,'后卫',23,'182','Al Arabi SC',537.51,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (182,7,'Naceur Mohamed Manai',NULL,'前锋',24,'180','Al Shamal SC',461.75,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (183,8,'Gregor Kobel',NULL,'门将',29,'196','Borussia Dortmund',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (184,8,'Miro Max Maria Muheim',NULL,'后卫',28,'182','Hamburger SV',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (185,8,'Silvan Dominic Widmer',NULL,'后卫',33,'183','1. FSV Mainz 05',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (186,8,'Nico Elvedi',NULL,'后卫',30,'189','Borussia Mönchengladbach',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (187,8,'Manuel Obafemi Akanji',NULL,'后卫',31,'188','FC Internazionale Milano',1700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (188,8,'Denis Lemi Zakaria',NULL,'中场',30,'189','AS Monaco',1654.67,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (189,8,'Breel Donald Embolo',NULL,'前锋',29,'184','Stade Rennais FC',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (190,8,'Remo Marco Freuler',NULL,'中场',34,'181','Bologna FC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (191,8,'Johan Kula Manzambi',NULL,'中场',21,'182','SC Freiburg',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (192,8,'Granit Xhaka',NULL,'中场',34,'183','Sunderland AFC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (193,8,'Dan Ndoye',NULL,'前锋',26,'184','Nottingham Forest FC',3200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (194,8,'Yvon Landry Mvogo',NULL,'门将',32,'190','FC Lorient',1691.84,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (195,8,'Ricardo Ivan Rodriguez',NULL,'后卫',34,'182','Real Betis',1368.61,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (196,8,'Ardon Jashari',NULL,'中场',24,'181','AC Milan',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (197,8,'Djibril Ibrahima Sow',NULL,'中场',29,'183','Sevilla FC',1286.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (198,8,'Christian Andreas Fassnacht',NULL,'前锋',33,'185','BSC Young Boys',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (199,8,'Ruben Estephan Vargas',NULL,'前锋',28,'179','Sevilla FC',998.37,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (200,8,'Eray Ervin Coemert',NULL,'后卫',28,'183','Valencia CF',558.35,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (201,8,'Noah Arinzechukwu Okafor',NULL,'前锋',26,'185','Leeds United FC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (202,8,'Michel Aebischer',NULL,'中场',29,'183','Pisa SC',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (203,8,'Marvin Keller',NULL,'门将',24,'189','BSC Young Boys',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (204,8,'Fabian Rieder',NULL,'中场',24,'181','FC Augsburg',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (205,8,'Mohamed Zeki Amdouni',NULL,'前锋',26,'183','Burnley FC',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (206,8,'Aurèle Florian Amenda',NULL,'后卫',23,'194','Eintracht Frankfurt',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (207,8,'Luca Antony Jaquez',NULL,'后卫',23,'187','VfB Stuttgart',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (208,8,'Cedric Jan Itten',NULL,'前锋',30,'190','Fortuna Düsseldorf',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (209,9,'Ramsés Alisson',NULL,'门将',34,'193','Liverpool FC',3494.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (210,9,'José Ederson Silva',NULL,'中场',27,'184','Atalanta Bergamo',2818.33,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (211,9,'Gabriel Gabriel Magalhaes',NULL,'后卫',29,'190','Arsenal FC',3525.58,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (212,9,'MARQUINHOSMarcos',NULL,'后卫',32,'183','Paris Saint-Germain',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (213,9,'Henrique',NULL,'中场',34,'185','Manchester United FC',1905.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (214,9,'Sandro Alex',NULL,'后卫',35,'180','CR Flamengo',3338.7,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (215,9,'José Vinicius',NULL,'前锋',26,'176','Real Madrid C. F.',1481.23,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (216,9,'GUIMARAESBruno Bruno',NULL,'中场',29,'182','Newcastle United FC',4679.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (217,9,'Matheus Matheus Cunha',NULL,'前锋',27,'183','Manchester United FC',5077.66,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (218,9,'Neymar Neymar Jr',NULL,'前锋',34,'175','Santos FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (219,9,'Raphael Raphinha',NULL,'前锋',30,'176','FC Barcelona',7000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (220,9,'Weverton Weverton',NULL,'门将',39,'189','Grêmio FBPA',4242.34,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (221,9,'Luiz Danilo',NULL,'后卫',35,'184','CR Flamengo',2271.82,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (222,9,'Bremer Bremer',NULL,'后卫',29,'188','Juventus FC',4365.23,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (223,9,'PEREIRALeonardo Leo',NULL,'后卫',30,'189','CR Flamengo',2611.86,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (224,9,'Douglas Douglas Santos',NULL,'后卫',32,'173','FC Zenit St. Petersburg',1558.7,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (225,9,'Henrique Fabinho',NULL,'中场',33,'188','Al Ittihad',4056.05,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (226,9,'Danilo Danilo Santos',NULL,'中场',25,'177','Botafogo',3208.26,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (227,9,'Felipe Endrick',NULL,'前锋',20,'172','Olympique Lyonnais',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (228,9,'Lucas Lucas Paqueta',NULL,'中场',29,'183','CR Flamengo',4917.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (229,9,'Henrique André Luiz',NULL,'前锋',25,'182','FC Zenit St. Petersburg',3383.93,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (230,9,'MARTINELLIGabriel Gabriel',NULL,'前锋',25,'178','Arsenal FC',4075.48,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (231,9,'Ederson Ederson',NULL,'门将',33,'188','Fenerbahçe SK',4662.33,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (232,9,'IBANEZRoger Roger',NULL,'后卫',28,'186','Al Ahli FC',2411.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (233,9,'Thiago Igor Thiago',NULL,'前锋',25,'190','Brentford FC',3987.09,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (234,9,'Vitor Rayan',NULL,'前锋',20,'187','AFC Bournemouth',2650.13,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (235,10,'Yassine Bounou',NULL,'门将',35,'192','Al Hilal SC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (236,10,'Achraf Hakimi',NULL,'后卫',28,'180','Paris Saint-Germain',8000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (237,10,'Noussair Mazraoui',NULL,'后卫',29,'183','Manchester United FC',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (238,10,'Sofyan Amrabat',NULL,'中场',30,'185','Real Betis',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (239,10,'Marwane Saadane',NULL,'后卫',34,'185','Al Fateh SC',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (240,10,'Ayyoub Bouaddi',NULL,'中场',19,'185','Lille OSC',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (241,10,'Chemsdine Talbi',NULL,'中场',21,'175','Sunderland AFC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (242,10,'Azz-Eddine Ounahi',NULL,'中场',26,'182','Girona FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (243,10,'Soufiane Rahimi',NULL,'前锋',30,'180','Al Ain FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (244,10,'Brahim Diaz',NULL,'前锋',27,'170','Real Madrid C. F.',4405.42,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (245,10,'Ismael Saibari',NULL,'中场',25,'185','PSV Eindhoven',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (246,10,'Monir El Kajoui',NULL,'门将',37,'190','RS Berkane',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (247,10,'Zakaria El Ouahdi',NULL,'后卫',25,'171','KRC Genk',1700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (248,10,'Issa Laye Lucas Jean Diop',NULL,'后卫',29,'194','Fulham FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (249,10,'Samir El Mourabet',NULL,'中场',21,'187','RC Strasbourg',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (250,10,'Gessime Ben Youssef Mustapha Yassine',NULL,'中场',21,'172','RC Strasbourg',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (251,10,'Mohamed Amine Sbai',NULL,'前锋',26,'175','Angers SCO',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (252,10,'Chadi Riad',NULL,'后卫',23,'186','Crystal Palace FC',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (253,10,'Youssef Belammari',NULL,'后卫',28,'175','Al Ahly FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (254,10,'Ayoub El Kaabi',NULL,'前锋',33,'182','Olympiacos FC',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (255,10,'Ayoube Amaimouni',NULL,'前锋',22,'179','Eintracht Frankfurt',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (256,10,'Ahmed Reda Tagnaouti',NULL,'门将',30,'194','ASFAR',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (257,10,'Bilal El Khannouss',NULL,'中场',22,'180','VfB Stuttgart',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (258,10,'Neil Yoni El Aynaoui',NULL,'中场',25,'185','AS Roma',2300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (259,10,'Redouane Halhal',NULL,'后卫',23,'189','KV Mechelen',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (260,10,'Anass Salah Eddine',NULL,'后卫',24,'181','PSV Eindhoven',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (261,11,'Johny Placide',NULL,'门将',38,'181','SC Bastia',25.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (262,11,'Carlens Jean Fedlaire Ruby Arcus',NULL,'后卫',30,'180','Angers SCO',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (263,11,'Keeto Thermoncy',NULL,'后卫',20,'179','BSC Young Boys',10.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (264,11,'Ricardo Ade',NULL,'后卫',36,'190','LDU Quito',30.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (265,11,'Hannes Piterson Delcroix',NULL,'后卫',27,'183','FC Lugano',480.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (266,11,'Carl Fred Sainte',NULL,'中场',24,'182','El Paso Locomotive FC',12.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (267,11,'Derrick Burckley Etienne',NULL,'前锋',30,'178','Toronto FC',223.44,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (268,11,'Martin Yves Roberns Didier Experience',NULL,'后卫',27,'178','AS Nancy',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (269,11,'Duckens Nazon',NULL,'前锋',32,'181','Esteghlal Tehran FC',160.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (270,11,'Jean Ricner Bellegarde',NULL,'中场',28,'170','Wolverhampton Wanderers FC',1600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (271,11,'Don Deedson Deedson',NULL,'前锋',25,'178','FC Dallas',343.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (272,11,'Alexandre Jr Pierre',NULL,'门将',25,'190','FC Sochaux-Montbéliard',10.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (273,11,'Markhus Lacroix',NULL,'后卫',33,'175','Colorado Springs Switchbacks FC',12.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (274,11,'Garven-Michee Metusala',NULL,'后卫',27,'186','Colorado Springs Switchbacks FC',20.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (275,11,'Ruben Fritzner Providence',NULL,'前锋',25,'178','Almere City FC',30.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (276,11,'Lenny Alvin Pico Joseph',NULL,'前锋',26,'182','Ferencvárosi TC',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (277,11,'Danley Jean Jacques',NULL,'中场',26,'182','Philadelphia Union',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (278,11,'Wilson Isidor',NULL,'前锋',26,'184','Sunderland AFC',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (279,11,'Yassin Enzo Fortune',NULL,'前锋',27,'186','FC Vizela',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (280,11,'Frantzdy Pierrot',NULL,'前锋',31,'194','Çaykur Rizespor',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (281,11,'Josue Jeremie Casimir',NULL,'前锋',25,'178','AJ Auxerre',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (282,11,'Jean-Kévin Duverne',NULL,'后卫',29,'184','KAA Gent',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (283,11,'Josue Duverger',NULL,'门将',26,'187','FC Cosmos Koblenz',12.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (284,11,'Wilguens Raphael Polynice Paugain',NULL,'后卫',25,'180','SV Zulte Waregem',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (285,11,'Dominique Celidor Simon',NULL,'中场',26,'178','FC Tatran Pre š ov',12.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (286,11,'Olivier Woodensky Pierre',NULL,'中场',22,'177','Violette AC',10.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (287,12,'Angus Fraser James Gunn',NULL,'门将',30,'196','Nottingham Forest FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (288,12,'Aaron Buchanan Hickey',NULL,'后卫',24,'185','Brentford FC',1600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (289,12,'Andrew Henry Robertson',NULL,'后卫',32,'178','Liverpool FC',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (290,12,'Mc',NULL,'中场',30,'193','SSC Napoli',786.57,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (291,12,'Grant Campbell Hanley',NULL,'后卫',35,'188','Hibernian FC',20.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (292,12,'Kieran Tierney',NULL,'后卫',29,'180','Celtic FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (293,12,'Mc',NULL,'中场',32,'178','Aston Villa FC',786.57,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (294,12,'Tyler Robert Fletcher',NULL,'中场',19,'183','Manchester United FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (295,12,'Lyndon John Dykes',NULL,'前锋',31,'188','Charlton Athletic FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (296,12,'Che Sac Everton Fred Adams',NULL,'前锋',30,'175','Torino FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (297,12,'Ryan Christie',NULL,'中场',31,'178','AFC Bournemouth',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (298,12,'Liam Patrick Kelly',NULL,'门将',30,'184','Rangers FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (299,12,'Jack William Hendry',NULL,'后卫',31,'192','Al Ettifaq FC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (300,12,'Ross Cameron Stewart',NULL,'前锋',30,'188','Southampton FC',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (301,12,'John Francis Souttar',NULL,'后卫',30,'186','Rangers FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (302,12,'Dominic John Hyam',NULL,'后卫',31,'188','Wrexham AFC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (303,12,'Ben Gannon Gannon-Doak',NULL,'前锋',21,'173','AFC Bournemouth',291.84,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (304,12,'George David Eric Hirst',NULL,'前锋',27,'191','Ipswich Town FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (305,12,'Lewis Ferguson',NULL,'中场',27,'181','Bologna FC',1400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (306,12,'Lawrence Shankland',NULL,'前锋',31,'185','Heart Of Midlothian FC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (307,12,'Craig Sinclair Gordon',NULL,'门将',44,'193','Heart Of Midlothian FC',5.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (308,12,'Nathan Kenneth Patterson',NULL,'后卫',25,'183','Everton FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (309,12,'Mc',NULL,'中场',34,'183','Norwich City FC',786.57,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (310,12,'Anthony Ralston',NULL,'后卫',28,'178','Celtic FC',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (311,12,'Findlay Kenneth Curtis',NULL,'前锋',20,'180','Kilmarnock FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (312,12,'Mc',NULL,'后卫',30,'189','GNK Dinamo Zagreb',786.57,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (313,13,'Matthew Charles Turner',NULL,'门将',32,'190','New England Revolution',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (314,13,'Sergiño Gianni Dest',NULL,'后卫',26,'173','PSV Eindhoven',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (315,13,'Christopher Jeffrey Richards',NULL,'后卫',26,'189','Crystal Palace FC',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (316,13,'Tyler Shaan Adams',NULL,'中场',27,'175','AFC Bournemouth',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (317,13,'Antonee Robinson',NULL,'后卫',29,'183','Fulham FC',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (318,13,'Auston Levi-Jesaiah Trusty',NULL,'后卫',28,'190','Celtic FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (319,13,'Giovanni Alejandro Reyna',NULL,'中场',24,'187','Borussia Mönchengladbach',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (320,13,'Mc',NULL,'中场',28,'180','Juventus FC',2037.57,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (321,13,'Ricardo Daniel Pepi',NULL,'前锋',23,'185','PSV Eindhoven',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (322,13,'Christian Mate Pulisic',NULL,'前锋',28,'177','AC Milan',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (323,13,'Brenden Russell Aaronson',NULL,'前锋',26,'177','Leeds United FC',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (324,13,'Miles Gordon Robinson',NULL,'后卫',29,'187','FC Cincinnatti',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (325,13,'Timothy Michael Ream',NULL,'后卫',39,'186','Charlotte FC',15.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (326,13,'Sebastian Matthew Berhalter',NULL,'中场',25,'175','Vancouver Whitecaps FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (327,13,'Cristian Roldan',NULL,'中场',31,'173','Seattle Sounders FC',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (328,13,'Alexander Michael Freeman',NULL,'后卫',22,'188','Villarreal CF',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (329,13,'Malik Leon Tillman',NULL,'中场',24,'187','Bayer 04 Leverkusen',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (330,13,'Maximilian Michael Arfsten',NULL,'后卫',25,'185','Columbus Crew',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (331,13,'Haji Amir Wright',NULL,'前锋',28,'191','Coventry City FC',1600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (332,13,'Folarin Jolaoluwa Balogun',NULL,'前锋',25,'179','AS Monaco',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (333,13,'Timothy Tarpeh Weah',NULL,'前锋',26,'183','Olympique Marseille',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (334,13,'Mc',NULL,'后卫',27,'186','Toulouse FC',2037.57,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (335,13,'Joseph Michael Scally',NULL,'后卫',24,'184','Borussia Mönchengladbach',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (336,13,'Matthew Andrew Geary Freese',NULL,'门将',28,'198','New York City FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (337,13,'Christopher Keith Brady',NULL,'门将',22,'193','Chicago Fire FC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (338,13,'Alejandro Zendejas',NULL,'前锋',28,'167','Club América',717.24,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (339,14,'Roberto Junior Fernandez',NULL,'门将',38,'191','Cerro Porteño',287.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (340,14,'Victor Gustavo Velazquez',NULL,'后卫',35,'189','Cerro Porteño',444.67,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (341,14,'Omar Federico Alderete',NULL,'后卫',30,'190','Sunderland AFC',555.22,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (342,14,'Juan Jose Caceres',NULL,'后卫',26,'187','FC Dynamo Moscow',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (343,14,'Fabián Cornelio Balbuena',NULL,'后卫',35,'188','Grêmio FBPA',315.85,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (344,14,'Júnior Osmar Ignacio Alonso',NULL,'后卫',33,'184','Atlético Mineiro',430.29,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (345,14,'Ramón Sosa',NULL,'中场',27,'178','SE Palmeiras',669.43,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (346,14,'Diego Alexander Gomez',NULL,'中场',23,'183','Brighton & Hove Albion FC',541.69,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (347,14,'Arnaldo Antonio Sanabria',NULL,'前锋',30,'180','US Cremonese',414.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (348,14,'Miguel Angel Almiron',NULL,'中场',32,'178','Atlanta United FC',730.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (349,14,'Mauricio Mauricio',NULL,'中场',25,'175','SE Palmeiras',450.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (350,14,'Orlando Daniel Gill',NULL,'门将',26,'190','CA San Lorenzo',741.76,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (351,14,'Jose Maria Canale',NULL,'后卫',30,'192','CA Lanús',722.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (352,14,'Adrián Andrés Cubas',NULL,'中场',30,'166','Vancouver Whitecaps FC',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (353,14,'Gustavo Raul Gomez',NULL,'后卫',33,'179','SE Palmeiras',261.28,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (354,14,'Damián Josue Bobadilla',NULL,'中场',25,'180','São Paulo FC',331.81,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (355,14,'Alejandro Sebastian Romero Gamarra',NULL,'前锋',31,'165','Al Ain FC',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (356,14,'Alex Adrian Arce',NULL,'前锋',31,'188','CS Independiente Rivadavia',596.21,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (357,14,'Julio Cesar Enciso',NULL,'前锋',22,'168','RC Strasbourg',313.72,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (358,14,'Braian Oscar Ojeda',NULL,'中场',26,'173','Orlando City SC',665.87,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (359,14,'Gabriel Avalos',NULL,'前锋',35,'185','CA Independiente',258.54,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (360,14,'Gastón Hernán Olveira',NULL,'门将',33,'191','Club Olimpia',759.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (361,14,'Matias Galarza',NULL,'中场',24,'175','Atlanta United FC',755.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (362,14,'Gustavo Ruben Caballero',NULL,'中场',25,'189','Portsmouth FC',667.38,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (363,14,'Isidro Miguel Pitta',NULL,'前锋',27,'185','Red Bull Bragantino',675.35,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (364,14,'Alexandro Maidana',NULL,'后卫',21,'173','CA Talleres',677.55,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (365,15,'Mathew David Ryan',NULL,'门将',34,'184','Levante UD',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (366,15,'Milos Degenek',NULL,'后卫',32,'187','APOEL FC',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (367,15,'Alessandro Circati',NULL,'后卫',23,'191','Parma',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (368,15,'Jacob Michael Italiano',NULL,'后卫',25,'177','Grazer AK',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (369,15,'Jordan Jacob Bos',NULL,'后卫',24,'180','Feyenoord Rotterdam',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (370,15,'Jason Kato Geria',NULL,'后卫',33,'181','Albirex Niigata',35.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (371,15,'Mathew Allan Leckie',NULL,'前锋',35,'181','Melbourne City FC',30.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (372,15,'Connor Isaac Metcalfe',NULL,'中场',27,'183','FC St. Pauli',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (373,15,'Mohamed Toure',NULL,'前锋',22,'186','Norwich City FC',401.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (374,15,'Ajdin Hrustic',NULL,'前锋',30,'180','SC Heracles Almelo',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (375,15,'Awer Bul Mabil',NULL,'前锋',31,'178','CD Castellón',130.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (376,15,'Paul David Izzo',NULL,'门将',31,'184','Randers FC',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (377,15,'Aiden Connor Oneill',NULL,'中场',28,'180','New York City FC',627.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (378,15,'Cameron Peter Devlin',NULL,'中场',28,'170','Heart Of Midlothian FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (379,15,'Kai Clifton Trewin',NULL,'后卫',25,'183','New York City FC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (380,15,'Aziz Behich',NULL,'后卫',36,'170','Melbourne City FC',25.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (381,15,'Nestory Irankunda',NULL,'前锋',20,'165','Watford FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (382,15,'Patrick Thomas Beach',NULL,'门将',23,'189','Melbourne City FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (383,15,'Harry James Souttar',NULL,'后卫',28,'198','Leicester City FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (384,15,'Cristian Volpato',NULL,'前锋',23,'187','US Sassuolo',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (385,15,'Cameron Robert Burgess',NULL,'后卫',31,'194','Swansea City AFC',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (386,15,'Jackson Alexander Irvine',NULL,'中场',33,'189','FC St. Pauli',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (387,15,'Nishan Matthew Velupillay',NULL,'前锋',25,'181','Melbourne Victory FC',65.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (388,15,'Paul Michael Junior Okon-Engstler',NULL,'中场',21,'185','Sydney FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (389,15,'Lucas Herrington',NULL,'后卫',19,'193','Colorado Rapids',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (390,15,'Tete Owen Yengi',NULL,'前锋',26,'197','FC Machida Zelvia',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (391,16,'Fehmi Mert Gunok',NULL,'门将',37,'196','Fenerbahçe SK',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (392,16,'Mehmet Zeki Celik',NULL,'后卫',29,'180','AS Roma',1400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (393,16,'Merih Demiral',NULL,'后卫',28,'190','Al Ahli FC',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (394,16,'Ça ğ lar Soyuncu',NULL,'后卫',30,'185','Fenerbahçe SK',1481.21,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (395,16,'Salih Ozcan',NULL,'中场',28,'182','Borussia Dortmund',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (396,16,'Orkun Kokcu',NULL,'中场',26,'175','Be ş ikta ş  JK',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (397,16,'Muhammed Kerem Akturkoglu',NULL,'前锋',28,'172','Fenerbahçe SK',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (398,16,'Arda Guler',NULL,'前锋',21,'175','Real Madrid C. F.',9000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (399,16,'Deniz Daniel Gul',NULL,'前锋',22,'192','FC Porto',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (400,16,'Hakan Calhanoglu',NULL,'中场',32,'178','FC Internazionale Milano',1600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (401,16,'Kenan Yildiz',NULL,'前锋',21,'187','Juventus FC',7500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (402,16,'Altay Bayindir',NULL,'门将',28,'198','Manchester United FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (403,16,'Evren Eren Elmali',NULL,'后卫',26,'181','Galatasaray SK',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (404,16,'Abdülker Bardakci',NULL,'后卫',32,'185','Galatasaray SK',474.9,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (405,16,'Ozan Muhammed Kabak',NULL,'后卫',26,'187','TSG Hoffenheim',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (406,16,'Ismailİsma Yuksek',NULL,'中场',27,'183','Fenerbahçe SK',851.37,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (407,16,'Can İrfan Kahveci',NULL,'前锋',31,'180','Kasımpa ş a SK',1119.13,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (408,16,'Mert Muldur',NULL,'后卫',27,'184','Fenerbahçe SK',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (409,16,'Yunus Akgun',NULL,'前锋',26,'173','Galatasaray SK',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (410,16,'Ferdi Erenay Kadioglu',NULL,'后卫',27,'174','Brighton & Hove Albion FC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (411,16,'Barı ş Alper Yilmaz',NULL,'前锋',26,'186','Galatasaray SK',620.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (412,16,'Kaan Ayhan',NULL,'中场',32,'185','Galatasaray SK',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (413,16,'Ugurcan Cakir',NULL,'门将',30,'191','Galatasaray SK',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (414,16,'Oguz Aydin',NULL,'前锋',26,'183','Fenerbahçe SK',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (415,16,'Samet Akaydin',NULL,'后卫',32,'190','Çaykur Rizespor',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (416,16,'Can Yılmaz Uzun',NULL,'前锋',21,'186','Eintracht Frankfurt',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (417,17,'Manuel Peter Neuer',NULL,'门将',40,'193','FC Bayern München',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (418,17,'Antonio Ruediger',NULL,'后卫',33,'190','Real Madrid C. F.',1667.73,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (419,17,'Waldemar Anton',NULL,'后卫',30,'189','Borussia Dortmund',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (420,17,'Jonathan Glao Tah',NULL,'后卫',30,'195','FC Bayern München',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (421,17,'Aleksandar Pavlovic',NULL,'中场',22,'188','FC Bayern München',9000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (422,17,'Joshua Walter Kimmich',NULL,'后卫',31,'177','FC Bayern München',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (423,17,'Kai Lukas Havertz',NULL,'前锋',27,'190','Arsenal FC',5500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (424,17,'Leon Christoph Goretzka',NULL,'中场',31,'189','FC Bayern München',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (425,17,'Jamie Jaleel Jeremy Leweling',NULL,'中场',25,'185','VfB Stuttgart',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (426,17,'Jamal Musiala',NULL,'中场',23,'180','FC Bayern München',10000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (427,17,'Nick Woltemade',NULL,'前锋',24,'198','Newcastle United FC',5500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (428,17,'Oliver Baumann',NULL,'门将',36,'187','TSG Hoffenheim',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (429,17,'Pascal Alexander GROß GROß Gross',NULL,'中场',35,'181','Brighton & Hove Albion FC',2359.11,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (430,17,'Maximilian Beier',NULL,'前锋',24,'185','Borussia Dortmund',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (431,17,'Nico Cédric Schlotterbeck',NULL,'后卫',27,'191','Borussia Dortmund',5500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (432,17,'Angelo Nicolas Stiller',NULL,'中场',25,'183','VfB Stuttgart',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (433,17,'Florian Richard Wirtz',NULL,'中场',23,'176','Liverpool FC',10000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (434,17,'Nathaniel Christopher Brown',NULL,'后卫',23,'176','Eintracht Frankfurt',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (435,17,'Leroy Aziz Sane',NULL,'中场',30,'183','Galatasaray SK',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (436,17,'Nadiem Amiri',NULL,'中场',30,'178','1. FSV Mainz 05',1700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (437,17,'Alexander Nuebel',NULL,'门将',30,'193','VfB Stuttgart',2197.32,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (438,17,'David Raum',NULL,'后卫',28,'180','RB Leipzig',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (439,17,'Felix Kalu Nmecha',NULL,'中场',26,'190','Borussia Dortmund',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (440,17,'Malick Thiaw',NULL,'后卫',25,'194','Newcastle United FC',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (441,17,'Forzan Assan Ouedraogo',NULL,'中场',20,'191','RB Leipzig',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (442,17,'Deniz Undav',NULL,'前锋',30,'179','VfB Stuttgart',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (443,18,'Eloy Victor Room',NULL,'门将',37,'190','Miami FC',20.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (444,18,'Shurandy Ruggerio Sambo',NULL,'后卫',25,'174','Sparta Rotterdam',130.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (445,18,'Juriën Godfried Juan Gaari',NULL,'后卫',33,'183','Abha Club',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (446,18,'Róshón Felix Romar Jordan Van Eijma',NULL,'后卫',28,'186','RKC Waalwijk',37.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (447,18,'Sherel Constancio Floranus',NULL,'后卫',28,'181','PEC Zwolle',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (448,18,'Godfried Roemeratoe',NULL,'中场',27,'178','RKC Waalwijk',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (449,18,'Juninho Gracielo Bacuna',NULL,'中场',29,'178','FC Volendam',170.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (450,18,'Livano Shyron Liomar Comenencia',NULL,'中场',22,'185','FC Zürich',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (451,18,'Jürgen Leonardo Locadia',NULL,'前锋',33,'193','Miami FC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (452,18,'Leandro Jones Johan Bacuna',NULL,'中场',35,'180','I ğ dır FK',90.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (453,18,'Jeremy Cornelis Jacobus Antonisse',NULL,'前锋',24,'164','AE Kifisia FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (454,18,'Juniffer Naigelino Hansen',NULL,'前锋',24,'176','Middlesbrough FC',270.59,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (455,18,'Tyrese Yurvencey Noslin',NULL,'前锋',24,'182','SC Telstar',75.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (456,18,'Kenji Joël Gorre',NULL,'前锋',32,'174','Maccabi Haifa FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (457,18,'Jainel Archenir Martha',NULL,'中场',23,'180','Rotherham United FC',461.2,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (458,18,'Jearl Erwin Margaritha',NULL,'前锋',26,'181','SK Beveren',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (459,18,'Brandley Mack-Olien Kuwas',NULL,'前锋',34,'181','FC Volendam',25.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (460,18,'Armando Maria Obispo',NULL,'后卫',27,'185','PSV Eindhoven',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (461,18,'Gervane Zjandric Adonnis Kastaneer',NULL,'前锋',30,'189','Terengganu FC',20.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (462,18,'Joshua Benjamin Brenet',NULL,'后卫',32,'181','Kayserispor',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (463,18,'Tahith Jose Girigorio Djorkaef Chong',NULL,'中场',27,'185','Shefield United FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (464,18,'Kevin Antonio Felida',NULL,'中场',27,'174','FC Den Bosch',35.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (465,18,'Riechedly Guillermo Bazoer',NULL,'后卫',30,'184','Konyaspor',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (466,18,'Deveron Lenny Fonville',NULL,'后卫',23,'188','NEC Nijmegen',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (467,18,'Tyrick Jeremy Bodak',NULL,'门将',24,'190','SC Telstar',2.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (468,18,'Trevor Irving Doornbusch',NULL,'门将',27,'188','VVV Venlo',565.02,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (469,19,'Yahia Fofana',NULL,'门将',26,'194','Çaykur Rizespor',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (470,19,'Ousmane Diomande',NULL,'后卫',23,'190','Sporting CP',4200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (471,19,'N''clomande Ghislain Konan',NULL,'后卫',31,'176','Gil Vicente FC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (472,19,'Jean Michael Seri',NULL,'中场',35,'168','NK Maribor',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (473,19,'Wilfried Stephane Singo',NULL,'后卫',26,'182','Galatasaray SK',2300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (474,19,'Seko Mohamed Fofana',NULL,'中场',31,'185','FC Porto',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (475,19,'Odilon Dorgeless Kossounou',NULL,'后卫',25,'191','Atalanta Bergamo',1068.86,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (476,19,'Franck Yannick Kessie',NULL,'中场',30,'183','Al Ahli FC',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (477,19,'Ange-Yoan Laurent Bonny',NULL,'前锋',23,'189','FC Internazionale Milano',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (478,19,'Simon Adingra',NULL,'前锋',24,'175','AS Monaco',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (479,19,'Yan Diomande',NULL,'前锋',20,'180','RB Leipzig',9000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (480,19,'Elye Delmas Wahi',NULL,'前锋',23,'181','OGC Nice',593.61,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (481,19,'Christopher Tea Domoraud Operi',NULL,'后卫',29,'183','Ba ş ak ş ehir FK',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (482,19,'Oumar Diakite',NULL,'前锋',23,'182','Cercle Brugge',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (483,19,'Amad Diallo',NULL,'前锋',24,'173','Manchester United FC',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (484,19,'Mohamed Kone',NULL,'门将',24,'186','Sporting Charleroi',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (485,19,'Guela Maho-Lewis Doue',NULL,'后卫',24,'187','RC Strasbourg',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (486,19,'Ibrahim Sangare',NULL,'中场',29,'191','Nottingham Forest FC',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (487,19,'Nicolas Pepe',NULL,'前锋',31,'183','Villarreal CF',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (488,19,'Emmanuel Elysee Djedje Agbadou',NULL,'后卫',29,'185','Be ş ikta ş  JK',364.16,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (489,19,'Obite Evan Ndicka',NULL,'后卫',27,'192','AS Roma',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (490,19,'Evann Ludovic Vidjannagni Guessand',NULL,'前锋',25,'188','Crystal Palace FC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (491,19,'Alban-Marc Lafont',NULL,'门将',27,'196','Panathinaikos FC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (492,19,'Bazoumana Toure',NULL,'前锋',20,'178','TSG Hoffenheim',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (493,19,'Parfait Guiagon',NULL,'中场',25,'165','Sporting Charleroi',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (494,19,'Christ Ravynel Inao Oulai',NULL,'中场',20,'173','Trabzonspor',2300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (495,20,'Hernán Ismael Galindez',NULL,'门将',39,'189','CA Huracán',30.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (496,20,'Félix Eduardo Torres',NULL,'后卫',29,'187','SC Internacional',1331.9,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (497,20,'Piero Martin Hincapie',NULL,'后卫',24,'183','Arsenal FC',745.96,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (498,20,'Joel Leandro Ordonez',NULL,'后卫',22,'188','Club Brugge',1021.33,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (499,20,'Jordy Jose Alcivar',NULL,'中场',27,'168','Independiente Del Valle',559.96,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (500,20,'Willian Joel Pacho',NULL,'后卫',25,'188','Paris Saint-Germain',1416.25,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (501,20,'Pervis Josue Estupinan',NULL,'后卫',28,'175','AC Milan',1218.45,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (502,20,'Anthony Lenin Valencia',NULL,'中场',23,'173','Royal Antwerp FC',1050.71,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (503,20,'John Yeboah',NULL,'前锋',26,'170','Venezia FC',631.67,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (504,20,'Ray Kendry Paez',NULL,'中场',19,'178','CA River Plate',997.37,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (505,20,'Kevin Jose Rodriguez',NULL,'前锋',26,'190','Royale Union Saint-Gilloise',604.92,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (506,20,'Wellington Moisés Ramirez',NULL,'门将',26,'185','AE Kifisia FC',1366.21,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (507,20,'Enner Remberto Valencia',NULL,'前锋',37,'177','CF Pachuca',1021.47,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (508,20,'Alan Steve Minda',NULL,'中场',23,'174','Atlético Mineiro',1096.2,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (509,20,'Pedro Jeampierre Vite',NULL,'中场',24,'172','Pumas UNAM',1300.28,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (510,20,'Jordy Josue Caicedo',NULL,'前锋',29,'186','CA Huracán',1275.01,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (511,20,'Ángelo Smit Preciado',NULL,'后卫',28,'174','Atlético Mineiro',553.39,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (512,20,'Denil Daniel Castillo',NULL,'中场',22,'189','FC Midtjylland',441.31,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (513,20,'Gonzalo Jordy Plata',NULL,'前锋',26,'178','CR Flamengo',438.14,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (514,20,'Nilson David Angulo',NULL,'前锋',23,'184','Sunderland AFC',866.13,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (515,20,'Alan Steven Franco',NULL,'中场',28,'175','Atlético Mineiro',623.79,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (516,20,'Gonzalo Roberto Valle',NULL,'门将',30,'186','LDU Quito',1438.25,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (517,20,'Moisés Isaac Caicedo',NULL,'中场',25,'178','Chelsea FC',1434.79,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (518,20,'Jeremy Alberto Arevalo',NULL,'前锋',21,'182','VfB Stuttgart',1593.82,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (519,20,'Jackson Gabriel Porozo',NULL,'后卫',26,'192','Club Tijuana',1173.39,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (520,20,'Yaimar Abel Medina',NULL,'后卫',22,'173','KRC Genk',1648.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (521,21,'Bart Verbruggen',NULL,'门将',24,'193','Brighton & Hove Albion FC',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (522,21,'Lutsharel Emiliano Geertruida',NULL,'后卫',26,'185','Sunderland AFC',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (523,21,'Marten Elco De Roon',NULL,'中场',35,'186','Atalanta Bergamo',320.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (524,21,'Virgil Van Dijk',NULL,'后卫',35,'195','Liverpool FC',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (525,21,'Nathan Benjamin Ake',NULL,'后卫',31,'180','Manchester City FC',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (526,21,'Paul Jan-Paul Van Hecke',NULL,'后卫',26,'189','Brighton & Hove Albion FC',4092.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (527,21,'Justin Dean Kluivert',NULL,'中场',27,'173','AFC Bournemouth',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (528,21,'Ryan Jiro Gravenberch',NULL,'中场',24,'190','Liverpool FC',8000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (529,21,'Wout François Maria Weghorst',NULL,'前锋',34,'197','AFC Ajax',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (530,21,'Memphis Depay',NULL,'前锋',32,'178','SC Corinthians',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (531,21,'Cody Mathès Gakpo',NULL,'前锋',27,'193','Liverpool FC',6000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (532,21,'Mats Henrik Berne Wieffer',NULL,'后卫',27,'189','Brighton & Hove Albion FC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (533,21,'Robin Gerardus Petrus Roefs',NULL,'门将',23,'193','Sunderland AFC',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (534,21,'Tijjani Martinus Jan Reijnders',NULL,'中场',28,'178','Manchester City FC',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (535,21,'Micky Van De Ven',NULL,'后卫',25,'193','Tottenham Hotspur FC',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (536,21,'Guus Berend Til',NULL,'中场',29,'188','PSV Eindhoven',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (537,21,'Noa Noëll Lang',NULL,'前锋',27,'176','Galatasaray SK',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (538,21,'Donyell Malen',NULL,'前锋',27,'178','AS Roma',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (539,21,'Brian Ebenezer Adjei Brobbey',NULL,'前锋',24,'181','Sunderland AFC',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (540,21,'Teun Koopmeiners',NULL,'中场',28,'185','Juventus FC',2909.13,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (541,21,'Frenkie De Jong',NULL,'中场',29,'181','FC Barcelona',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (542,21,'Denzel Justus Morris Dumfries',NULL,'后卫',30,'188','FC Internazionale Milano',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (543,21,'Mark Maria Hubertus Flekken',NULL,'门将',33,'195','Bayer 04 Leverkusen',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (544,21,'Crysencio Jilbert Sylverio Cir Summerville',NULL,'前锋',25,'172','West Ham United FC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (545,21,'Jorrel Evan Hato',NULL,'后卫',20,'182','Chelsea FC',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (546,21,'Quinten Ryan Crispito Timber',NULL,'中场',25,'176','Olympique Marseille',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (547,22,'Zion Suzuki',NULL,'门将',24,'190','Parma',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (548,22,'Yukinari Sugawara',NULL,'后卫',26,'179','SV Werder Bremen',550.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (549,22,'Shogo Taniguchi',NULL,'后卫',35,'185','Sint-Truiden VV',75.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (550,22,'Kou Itakura',NULL,'后卫',29,'188','AFC Ajax',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (551,22,'Yuto Nagatomo',NULL,'后卫',40,'170','FC Tokyo',10.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (552,22,'Shuto Machino',NULL,'前锋',27,'185','Borussia Mönchengladbach',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (553,22,'Ao Tanaka',NULL,'中场',28,'180','Leeds United FC',1300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (554,22,'Takefusa Kubo',NULL,'中场',25,'173','Real Sociedad',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (555,22,'Keisuke Goto',NULL,'前锋',21,'191','Sint-Truiden VV',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (556,22,'Ritsu Doan',NULL,'中场',28,'172','Eintracht Frankfurt',1700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (557,22,'Daizen Maeda',NULL,'中场',29,'173','Celtic FC',1300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (558,22,'Keisuke Osako',NULL,'门将',27,'188','Sanfrecce Hiroshima',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (559,22,'Keito Nakamura',NULL,'中场',26,'180','Stade Reims',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (560,22,'Junya Ito',NULL,'中场',33,'177','KRC Genk',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (561,22,'Daichi Kamada',NULL,'中场',30,'180','Crystal Palace FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (562,22,'Tsuyoshi Watanabe',NULL,'后卫',29,'184','Feyenoord Rotterdam',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (563,22,'Yuito Suzuki',NULL,'中场',25,'175','SC Freiburg',2400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (564,22,'Ayase Ueda',NULL,'前锋',28,'182','Feyenoord Rotterdam',1700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (565,22,'Koki Ogawa',NULL,'前锋',29,'186','NEC Nijmegen',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (566,22,'Ayumu Seko',NULL,'后卫',26,'186','Le Havre AC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (567,22,'Hiroki Ito',NULL,'后卫',27,'188','FC Bayern München',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (568,22,'Takehiro Tomiyasu',NULL,'后卫',28,'187','AFC Ajax',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (569,22,'Tomoki Hayakawa',NULL,'门将',27,'187','Kashima Antlers',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (570,22,'Kaishu Sano',NULL,'中场',26,'176','1. FSV Mainz 05',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (571,22,'Junnosuke Suzuki',NULL,'后卫',23,'180','FC København',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (572,22,'Kento Shiogai',NULL,'前锋',21,'180','VfL Wolfsburg',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (573,23,'Jacob Mikael Widell Zetterstrom',NULL,'门将',28,'197','Derby County FC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (574,23,'Gustaf Johan Lagerbielke',NULL,'后卫',26,'193','SC Braga',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (575,23,'Victor Jörgen Lindelof',NULL,'后卫',32,'187','Aston Villa FC',744.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (576,23,'Isak Malcolm Kwaku Hien',NULL,'后卫',27,'191','Atalanta Bergamo',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (577,23,'Gabriel Johan Gudmundsson',NULL,'后卫',27,'181','Leeds United FC',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (578,23,'Herman Nils Johansson',NULL,'后卫',29,'190','FC Dallas',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (579,23,'Lucas Erik Holger Bergvall',NULL,'中场',20,'187','Tottenham Hotspur FC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (580,23,'Daniel Jonathan Svensson',NULL,'后卫',24,'183','Borussia Dortmund',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (581,23,'Alexander Isak',NULL,'前锋',27,'190','Liverpool FC',8500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (582,23,'Erik Benjamin Nygren',NULL,'中场',25,'187','Celtic FC',1400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (583,23,'Anthony David Junior Elanga',NULL,'前锋',24,'178','Newcastle United FC',3200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (584,23,'Tobias Viktor Johansson',NULL,'门将',28,'187','Stoke City FC',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (585,23,'Ken Sema',NULL,'中场',33,'180','Pafos FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (586,23,'Hjalmar Ekdal',NULL,'后卫',28,'187','Burnley FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (587,23,'Carl Anders Theodor Starfelt',NULL,'后卫',31,'185','RC Celta Vigo',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (588,23,'Jesper Kewe Karlstrom',NULL,'中场',31,'182','Udinese',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (589,23,'Viktor Einar Gyokeres',NULL,'前锋',28,'189','Arsenal FC',6500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (590,23,'Yasin Ayari',NULL,'中场',23,'172','Brighton & Hove Albion FC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (591,23,'Mattias Olof Svanberg',NULL,'中场',27,'186','VfL Wolfsburg',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (592,23,'Eric Anders Smith',NULL,'后卫',29,'192','FC St. Pauli',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (593,23,'Alexander Olof Bernhardsson',NULL,'后卫',28,'184','Holstein Kiel',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (594,23,'Besfort Zeneli',NULL,'中场',24,'187','Royale Union Saint-Gilloise',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (595,23,'Bo Kristoffer Nordfeldt',NULL,'门将',37,'190','AIK Stockholm',17.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (596,23,'Elliot Karl Stroud',NULL,'后卫',24,'185','Mjällby AIF',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (597,23,'Håkan Gustaf Nilsson',NULL,'前锋',29,'197','Club Brugge',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (598,23,'Taha Abdi Ali',NULL,'前锋',28,'174','Malmö FF',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (599,24,'Abdelmouhib Chamakh',NULL,'门将',25,'189','Club Africain',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (600,24,'Ali Abdi',NULL,'后卫',33,'177','OGC Nice',901.94,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (601,24,'Montassar Omar Talbi',NULL,'后卫',28,'190','FC Lorient',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (602,24,'Omar Rekik',NULL,'后卫',25,'188','NK Maribor',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (603,24,'Adam Arous',NULL,'后卫',22,'188','Kasımpa ş a SK',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (604,24,'Dylan Daniel Mahmoud Bronn',NULL,'后卫',31,'186','Servette FC',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (605,24,'Mohamed Elyes Achouri',NULL,'前锋',27,'187','FC København',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (606,24,'Elias Saad',NULL,'前锋',27,'185','Hannover 96',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (607,24,'Hazem Mastouri',NULL,'前锋',29,'191','FC Dynamo Makhachkala',90.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (608,24,'Hannibal Mejbri',NULL,'中场',23,'177','Burnley FC',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (609,24,'Ismael Seifallah Gharbi',NULL,'中场',22,'180','FC Augsburg',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (610,24,'Ahmed Mortadha Ben Ouanes',NULL,'后卫',32,'188','Kasımpa ş a SK',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (611,24,'Rani Khedira',NULL,'中场',32,'188','1. FC Union Berlin',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (612,24,'Khalil Ayari',NULL,'中场',21,'174','Paris Saint-Germain',20.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (613,24,'Mohamed Hadj Mahmoud',NULL,'中场',26,'179','FC Lugano',432.29,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (614,24,'Aymen Dahmen',NULL,'门将',29,'188','CS Sfaxien',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (615,24,'Ellyes Joris Skhiri',NULL,'中场',31,'185','Eintracht Frankfurt',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (616,24,'Rayan Elloumi',NULL,'前锋',19,'180','Vancouver Whitecaps FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (617,24,'Firas Chaouat',NULL,'前锋',30,'185','Club Africain',35.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (618,24,'Yan Valery',NULL,'后卫',27,'181','BSC Young Boys',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (619,24,'Mohamed Amine Ben Hmida',NULL,'后卫',31,'181','Espérance De Tunisie',70.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (620,24,'Sabri Ben Hessen',NULL,'门将',30,'189','Étoile Du Sahel',394.19,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (621,24,'Moutaz Neffati',NULL,'后卫',22,'182','IFK Norrköping FK',25.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (622,24,'Raed Chikhaoui',NULL,'后卫',22,'191','US Monastir',15.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (623,24,'Anis Slimane',NULL,'中场',25,'188','Norwich City FC',268.04,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (624,24,'Sebastian Tounekti',NULL,'中场',24,'182','Celtic FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (625,25,'Thibaut Nicolas Courtois',NULL,'门将',34,'199','Real Madrid C. F.',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (626,25,'Zeno Koen Debast',NULL,'后卫',23,'189','Sporting CP',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (627,25,'Arthur Nicolas Theate',NULL,'后卫',26,'185','Eintracht Frankfurt',3510.48,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (628,25,'Brandon Erik Mechele',NULL,'后卫',33,'190','Club Brugge',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (629,25,'Maxim Peter De Cuyper',NULL,'后卫',26,'182','Brighton & Hove Albion FC',1077.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (630,25,'Axel Laurent Witsel',NULL,'中场',37,'186','Girona FC',3691.12,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (631,25,'Kevin De Bruyne',NULL,'中场',35,'181','SSC Napoli',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (632,25,'Youri Marion Tielemans',NULL,'中场',29,'176','Aston Villa FC',1947.94,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (633,25,'Romelu Lukaku',NULL,'前锋',33,'190','SSC Napoli',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (634,25,'Leandro Trossard',NULL,'前锋',32,'172','Arsenal FC',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (635,25,'Jeremy Baffour Doku',NULL,'前锋',24,'173','Manchester City FC',7500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (636,25,'Senne Lammens',NULL,'门将',24,'193','Manchester United FC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (637,25,'Mike Louis Penders',NULL,'门将',21,'200','RC Strasbourg',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (638,25,'Dodi Lukebakio',NULL,'前锋',29,'184','SL Benfica',2681.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (639,25,'Thomas Andre Meunier',NULL,'后卫',35,'190','Lille OSC',2895.49,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (640,25,'Koni De Winter',NULL,'后卫',24,'191','AC Milan',2300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (641,25,'Charles Marc De Ketelaere',NULL,'前锋',25,'192','Atalanta Bergamo',1989.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (642,25,'Joaquin Ronny Seys',NULL,'后卫',21,'178','Club Brugge',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (643,25,'Diego Manuel Moreira',NULL,'中场',22,'179','RC Strasbourg',2458.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (644,25,'Hans Vanaken',NULL,'中场',34,'195','Club Brugge',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (645,25,'Timothy Castagne',NULL,'后卫',31,'185','Fulham FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (646,25,'Alexis Jesse Saelemaekers',NULL,'中场',27,'180','AC Milan',2519.41,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (647,25,'Nicolas Thierry Raskin',NULL,'中场',25,'178','Rangers FC',3443.09,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (648,25,'Amadou Ba Onana',NULL,'中场',25,'192','Aston Villa FC',2712.2,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (649,25,'Nathan Ngoy',NULL,'后卫',23,'183','Lille OSC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (650,25,'Matias Fernandez-Pardo',NULL,'前锋',21,'188','Lille OSC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (651,26,'Elsayed Mohamed Mohamed Elshenawy',NULL,'门将',38,'191','Al Ahly FC',322.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (652,26,'Ahmed Ibrahim Yasser',NULL,'后卫',33,'185','Al Ahly FC',408.44,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (653,26,'Hany Gamal Mohamed Hany',NULL,'后卫',30,'175','Al Ahly FC',918.52,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (654,26,'Abdelmegeed Abdelsalam Hossam Abdelmaguid',NULL,'后卫',25,'193','Zamalek SC',850.05,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (655,26,'Abdelaziz Moustafa Ramy Rabia',NULL,'后卫',33,'183','Al Ain FC',986.95,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (656,26,'Abdelmoneim Elsayed Mohamed',NULL,'后卫',27,'184','OGC Nice',854.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (657,26,'Ahmed Ibrahim Trezeguet',NULL,'前锋',32,'181','Al Ahly FC',794.66,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (658,26,'Ashour Metwaly Emam',NULL,'中场',28,'180','Al Ahly FC',416.14,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (659,26,'Mohamed Abdelkarim Hamza',NULL,'前锋',18,'182','FC Barcelona',905.71,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (660,26,'Hamed Mahrous Mohamed Salah',NULL,'前锋',34,'175','Liverpool FC',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (661,26,'Mohamed Zaky Mostafa Zico',NULL,'中场',29,'179','Pyramids FC',1078.17,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (662,26,'Yousry Fouad Haissem Hassan',NULL,'前锋',24,'175','Real Oviedo',828.44,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (663,26,'Mohamed Aboelfetouh Ahmed Fatouh',NULL,'后卫',28,'177','Zamalek SC',1045.83,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (664,26,'Fathy Abdelhalim Hamdy Fathy',NULL,'中场',32,'183','Al Wakrah SC',958.02,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (665,26,'Hafez Ramadan Karim Hafez',NULL,'后卫',30,'174','Pyramids FC',731.42,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (666,26,'Mohamed Soliman Mahdy Soliman',NULL,'门将',39,'189','Zamalek SC',675.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (667,26,'Mostafa Ahmed Mohanad Lashin',NULL,'中场',30,'186','Pyramids FC',373.6,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (668,26,'Aly Elmahdy Nabil',NULL,'中场',30,'179','Al Najmah SC',680.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (669,26,'Attia Fahim Marawan Attia',NULL,'中场',28,'176','Al Ahly FC',543.66,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (670,26,'Adel Aly Mohamed Ibrahim',NULL,'前锋',25,'178','FC Nordsjælland',768.82,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (671,26,'Saber Abdelmohsen Mahmoud',NULL,'中场',25,'170','ZED FC',971.72,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (672,26,'Mohamed Abdelsalam Omar',NULL,'前锋',27,'180','Manchester City FC',300.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (673,26,'Abdelaziz Mohame Mostafa',NULL,'门将',26,'195','Al Ahly FC',738.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (674,26,'Abdelghaffar Abdel Tarek Alaa',NULL,'后卫',24,'178','ZED FC',632.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (675,26,'Mostafa Mohamed Zizo',NULL,'前锋',30,'175','Al Ahly FC',462.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (676,26,'Alaaeldin Soliman Mohamed Alaa',NULL,'门将',27,'188','El Gouna FC',311.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (677,27,'Ali Reza Beiranvand',NULL,'门将',34,'195','Tractor Sazi Tabriz FC',1357.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (678,27,'Saleh Hardani',NULL,'后卫',28,'176','Esteghlal Tehran FC',625.01,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (679,27,'Ehsan Hajisafi',NULL,'后卫',36,'178','Sepahan SC',1760.66,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (680,27,'Shojae Khalilzadeh',NULL,'后卫',37,'183','Tractor Sazi Tabriz FC',20.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (681,27,'Milad Mohammadi',NULL,'后卫',33,'175','Persepolis FC',1053.89,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (682,27,'Saeid Ezatolahi',NULL,'中场',30,'189','Shabab Al Ahli Club',1216.31,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (683,27,'Alireza Jahanbakhsh',NULL,'中场',33,'180','FCV Dender EH',1030.87,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (684,27,'Mohammad Mohebbi',NULL,'中场',28,'187','FC Rostov',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (685,27,'Mehdi Taremi',NULL,'前锋',34,'187','Olympiacos FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (686,27,'Mehdi Ghayedi',NULL,'前锋',28,'166','Al Nasr SC',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (687,27,'Ali Alipour',NULL,'前锋',31,'181','Persepolis FC',1042.34,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (688,27,'Seyedpayam Niazmand',NULL,'门将',31,'193','Persepolis FC',75.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (689,27,'Mohammadhossein Kanani',NULL,'后卫',32,'188','Persepolis FC',1328.47,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (690,27,'Seyed Saman Ghoddos',NULL,'中场',33,'176','Al Ittihad Kalba SCC',930.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (691,27,'Roozbeh Cheshmi',NULL,'中场',33,'192','Esteghlal Tehran FC',30.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (692,27,'Mahdi Torabi',NULL,'中场',32,'185','Tractor Sazi Tabriz FC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (693,27,'Arya Yousefi',NULL,'后卫',24,'181','Sepahan SC',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (694,27,'Amirhossein Hosseinzadeh',NULL,'前锋',26,'178','Tractor Sazi Tabriz FC',1461.86,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (695,27,'Ali Nemati',NULL,'后卫',30,'182','Foolad Khuzestan FC',2.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (696,27,'Shahriyar Moghanloo',NULL,'前锋',32,'189','Al Ittihad Kalba SCC',90.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (697,27,'Mohammad Ghorbani',NULL,'中场',25,'190','Al Wahda SC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (698,27,'Seyedhossein Hosseini',NULL,'门将',34,'189','Sepahan SC',55.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (699,27,'Ramin Rezaeian',NULL,'后卫',36,'184','Foolad Khuzestan FC',987.92,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (700,27,'Dennis Dargahi',NULL,'前锋',29,'182','Standard Liège',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (701,27,'Danial Iri',NULL,'后卫',23,'182','Malavan Anzali FC',15.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (702,27,'Amirmohammad Razaghinia',NULL,'中场',20,'187','Esteghlal Tehran FC',15.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (703,28,'Maxime Teremoana Crocombe',NULL,'门将',33,'190','Millwall FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (704,28,'Timothy John Payne',NULL,'后卫',32,'179','Wellington Phoenix FC',35.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (705,28,'Francis De Vries',NULL,'后卫',32,'181','Auckland FC',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (706,28,'Tyler Grant Bindon',NULL,'后卫',21,'190','Shefield United FC',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (707,28,'Michael Joseph Boxall',NULL,'后卫',38,'191','Minnesota United FC',15.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (708,28,'Joe Zen Robert Bell',NULL,'中场',27,'182','Viking Stavanger',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (709,28,'Logan Tipene Rogerson',NULL,'前锋',28,'182','Auckland FC',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (710,28,'Marko Seufatu Nikola Stamenic',NULL,'中场',24,'188','Swansea City AFC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (711,28,'Christopher Grant Wood',NULL,'前锋',35,'191','Nottingham Forest FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (712,28,'Sarpreet Singh',NULL,'中场',27,'180','Wellington Phoenix FC',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (713,28,'Elijah Henry Just',NULL,'中场',26,'176','Motherwell FC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (714,28,'Alexander Noah Paulsen',NULL,'门将',24,'193','Lechia Gda ń sk',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (715,28,'Liberato Gianpaolo Cacace',NULL,'后卫',26,'182','Wrexham AFC',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (716,28,'Alex Arthur Rufer',NULL,'中场',30,'180','Wellington Phoenix FC',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (717,28,'Nando Zen Pijnaker',NULL,'后卫',27,'185','Auckland FC',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (718,28,'Finn Surman',NULL,'后卫',23,'190','Portland Timbers',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (719,28,'Kosta Barbarouses',NULL,'前锋',36,'171','WS Wanderers FC',251.42,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (720,28,'Benjamin Peter Waine',NULL,'前锋',25,'185','Port Vale FC',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (721,28,'Benjamin Craig Old',NULL,'中场',24,'173','AS Saint-Etienne',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (722,28,'Mc',NULL,'中场',27,'180','Silkeborg IF',389.15,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (723,28,'Jesse Carmichael Randall',NULL,'前锋',24,'176','Auckland FC',90.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (724,28,'Michael Cornelis Woud',NULL,'门将',27,'196','Auckland FC',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (725,28,'Ryan Jared Thomas',NULL,'中场',32,'176','PEC Zwolle',65.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (726,28,'Callan Rennie Elliot',NULL,'后卫',27,'177','Auckland FC',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (727,28,'Lachlan Ryan Bayliss',NULL,'中场',24,'178','Newcastle United Jets FC',55.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (728,28,'Thomas Jefferson Smith',NULL,'后卫',36,'188','Braintree Town FC',5.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (729,29,'David Raya',NULL,'门将',31,'186','Arsenal FC',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (730,29,'Marc Pubill',NULL,'后卫',23,'191','Atlético De Madrid',6357.16,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (731,29,'Alejandro Grimaldo',NULL,'后卫',31,'171','Bayer 04 Leverkusen',10538.75,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (732,29,'Eric Garcia',NULL,'后卫',25,'183','FC Barcelona',9942.13,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (733,29,'Marcos Llorente',NULL,'后卫',31,'183','Atlético De Madrid',7491.89,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (734,29,'Mikel Merino',NULL,'中场',30,'188','Arsenal FC',10120.34,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (735,29,'Ferran Torres',NULL,'前锋',26,'183','FC Barcelona',7580.44,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (736,29,'Fabian Ruiz',NULL,'中场',30,'188','Paris Saint-Germain',5855.13,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (737,29,'Pablo Gavi',NULL,'中场',22,'173','FC Barcelona',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (738,29,'Daniel Olmo',NULL,'前锋',28,'179','FC Barcelona',11838.12,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (739,29,'Yeremy Jesús Pino',NULL,'前锋',24,'174','Crystal Palace FC',5274.16,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (740,29,'Pedro Antonio Porro',NULL,'后卫',27,'173','Tottenham Hotspur FC',9068.9,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (741,29,'Joan Garcia',NULL,'门将',25,'194','FC Barcelona',5534.04,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (742,29,'Aymeric Laporte',NULL,'后卫',32,'191','Athletic Club',7474.01,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (743,29,'Alejandro Baena',NULL,'中场',25,'172','Atlético De Madrid',10320.1,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (744,29,'Rodrigo Rodri',NULL,'中场',30,'190','Manchester City FC',6414.1,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (745,29,'Nicholas Williams',NULL,'前锋',24,'181','Athletic Club',5531.46,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (746,29,'Martin Zubimendi',NULL,'中场',27,'181','Arsenal FC',7560.75,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (747,29,'Lamine Yamal Yamal',NULL,'前锋',19,'183','FC Barcelona',20000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (748,29,'Pedro Pedri',NULL,'中场',24,'174','FC Barcelona',15000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (749,29,'Mikel Oyarzabal',NULL,'前锋',29,'181','Real Sociedad',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (750,29,'Pau Cubarsi',NULL,'后卫',19,'183','FC Barcelona',6591.3,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (751,29,'Unai Simon',NULL,'门将',29,'190','Athletic Club',10852.84,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (752,29,'Marc Cucurella',NULL,'后卫',28,'173','Chelsea FC',8485.93,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (753,29,'Victor Munoz',NULL,'前锋',23,'173','CA Osasuna',10965.76,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (754,29,'Borja Iglesias',NULL,'前锋',33,'187','RC Celta Vigo',5119.99,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (755,30,'José Vozinha',NULL,'门将',40,'189','GD Chaves',609.32,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (756,30,'Ianique Stopira',NULL,'后卫',38,'178','SCU Torreense',400.06,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (757,30,'Alberto Diney',NULL,'后卫',31,'185','Al Bataeh Club',368.35,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (758,30,'Carlos Pico Lopes',NULL,'后卫',34,'186','Shamrock Rovers FC',335.49,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (759,30,'Evans Logan Costa',NULL,'后卫',25,'190','Villarreal CF',198.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (760,30,'Lenini Kevin Pina',NULL,'中场',29,'177','FC Krasnodar',235.99,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (761,30,'Eduardo Jovane',NULL,'中场',28,'174','CF Estrela Da Amadora',281.86,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (762,30,'Paulo Joao Paulo',NULL,'中场',28,'180','FC FCSB',653.43,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (763,30,'BENCHIMOLGilson Gilson',NULL,'前锋',25,'187','FC Akron Tolyatti',481.64,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (764,30,'Gregory Jamiro Monteiro',NULL,'中场',33,'175','PEC Zwolle',672.27,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (765,30,'RODRIGUESGarry Garry',NULL,'中场',36,'173','Apollon Limassol',185.17,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (766,30,'Salomão Marcio',NULL,'门将',29,'186','PFC Montana',308.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (767,30,'CABRALSidny Sidny Lopes',NULL,'后卫',24,'176','SL Benfica',592.99,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (768,30,'Deroy Deroy Duarte',NULL,'中场',27,'177','PFC Ludogorets Razgrad',212.42,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (769,30,'Michael Laros Duarte',NULL,'中场',29,'180','Puskás Akadémia FC',174.05,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (770,30,'SEMEDOJair Yannick',NULL,'中场',31,'176','SC Farense',360.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (771,30,'Johnson Willy',NULL,'中场',32,'185','AC Omonia',659.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (772,30,'Emanuel Telmo',NULL,'中场',25,'180','Vitória SC',221.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (773,30,'Dailon Dailon Livramento',NULL,'前锋',25,'185','Casa Pia AC',255.06,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (774,30,'Isaac Ryan',NULL,'前锋',36,'178','I ğ dır FK',320.57,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (775,30,'Miguel Nuno Da Costa',NULL,'中场',35,'182','Ba ş ak ş ehir FK',413.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (776,30,'MOREIRASteven Steven',NULL,'后卫',32,'178','Columbus Crew',395.67,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (777,30,'Joaquim Cj Dos Santos',NULL,'门将',26,'189','San Diego FC',284.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (778,30,'Fabricio Wagner Pina',NULL,'后卫',24,'180','Trabzonspor',189.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (779,30,'PIRESKelvin Kelvin',NULL,'后卫',26,'193','SJK',452.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (780,30,'Sandro Helio Varela',NULL,'中场',24,'176','Maccabi Tel-Aviv FC',270.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (781,31,'Dhahi Nawaf Alaqidi',NULL,'门将',26,'186','Al Nassr FC',312.17,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (782,31,'Hassan Ali Majrashi',NULL,'后卫',27,'169','Al Ahli FC',572.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (783,31,'Mohammed Ali Lajami',NULL,'后卫',30,'177','Al Hilal SC',503.78,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (784,31,'Ali Abdulelah Alamri',NULL,'后卫',29,'185','Al Nassr FC',437.19,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (785,31,'Mohammed Hassan Altambakti',NULL,'后卫',27,'183','Al Hilal SC',484.26,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (786,31,'Essa Nasser Aldawsari',NULL,'中场',28,'178','Al Hilal SC',651.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (787,31,'Fahad Musab Aljuwayr',NULL,'中场',23,'175','Al Qadsiah FC',365.04,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (788,31,'Yahya Aiman Yahya',NULL,'前锋',25,'173','Al Nassr FC',524.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (789,31,'Tariq Feras',NULL,'前锋',26,'185','Al Ahli FC',463.35,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (790,31,'Mohammed Salem Aldawsari',NULL,'前锋',35,'173','Al Hilal SC',555.15,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (791,31,'Khalid Saleh',NULL,'前锋',33,'184','Al Ittihad',575.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (792,31,'Abdullah Saud Abdulhamid',NULL,'后卫',27,'172','RC Lens',516.32,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (793,31,'Meshari Nawaf Bu Washl',NULL,'后卫',27,'173','Al Nassr FC',645.95,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (794,31,'Kadish Hassan',NULL,'后卫',34,'179','Al Ittihad',365.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (795,31,'Mohammed Abdullah Alkhaibari',NULL,'中场',30,'175','Al Nassr FC',418.91,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (796,31,'Mubarak Ziyad Aljohani',NULL,'中场',25,'180','Al Ahli FC',510.42,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (797,31,'Essa Khalid Alghannam',NULL,'前锋',26,'171','Al Ettifaq FC',706.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (798,31,'Mohsen Ala Alhajji',NULL,'中场',31,'178','Neom SC',425.01,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (799,31,'Abdulrahman Abdullah Alhamddan',NULL,'前锋',27,'186','Al Nassr FC',688.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (800,31,'Ahmed Sultan Mandash',NULL,'前锋',32,'172','Al Hilal SC',573.32,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (801,31,'Khalil Mohammed Alowais',NULL,'门将',35,'185','Al Ula Saudi FC',250.21,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (802,31,'Ali Ahmed',NULL,'门将',35,'178','Al Qadsiah FC',503.29,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (803,31,'Ibrahim Mohamed',NULL,'中场',32,'191','Al Hilal SC',252.51,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (804,31,'Saad Moteb Alharbi',NULL,'后卫',26,'177','Al Hilal SC',463.48,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (805,31,'Abdullatif Jehad Thikri',NULL,'后卫',25,'184','Al Qadsiah FC',472.16,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (806,31,'Waheeb Mohammed Abu Alshamat',NULL,'后卫',24,'170','Al Qadsiah FC',717.26,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (807,32,'Sergio Ramón Rochet',NULL,'门将',33,'189','SC Internacional',1195.15,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (808,32,'José María Gimenez',NULL,'后卫',31,'186','Atlético De Madrid',1189.73,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (809,32,'Sebastián Enzo Caceres',NULL,'后卫',27,'180','Club América',654.16,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (810,32,'Ronald Federico Araujo',NULL,'后卫',27,'185','FC Barcelona',1786.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (811,32,'Manuel Ugarte',NULL,'中场',25,'182','Manchester United FC',723.67,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (812,32,'Rodrigo Bentancur',NULL,'中场',29,'187','Tottenham Hotspur FC',621.81,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (813,32,'Diego Nicolás De La Cruz',NULL,'中场',29,'167','CR Flamengo',2093.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (814,32,'Federico Santiago Valverde',NULL,'中场',28,'182','Real Madrid C. F.',1593.08,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (815,32,'Darwin Gabriel Nunez',NULL,'前锋',27,'185','Al Hilal SC',2095.63,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (816,32,'Giorgian Daniel De Arrascaeta',NULL,'中场',32,'177','CR Flamengo',841.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (817,32,'Facundo Pellistri',NULL,'前锋',25,'174','Panathinaikos FC',785.84,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (818,32,'Santiago Andres Mele',NULL,'门将',29,'185','CF Monterrey',1369.67,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (819,32,'Guillermo Varela',NULL,'后卫',33,'174','CR Flamengo',1188.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (820,32,'Agustin Canobbio',NULL,'中场',28,'176','Fluminense FC',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (821,32,'Emiliano Martinez',NULL,'中场',27,'184','SE Palmeiras',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (822,32,'Mathías Olivera',NULL,'后卫',29,'174','SSC Napoli',2136.97,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (823,32,'Matías Nicolas Vina',NULL,'后卫',29,'180','CA River Plate',1141.95,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (824,32,'Paul Brian Rodriguez',NULL,'前锋',26,'175','Club América',1668.01,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (825,32,'Rodrigo Sebastian Aguirre',NULL,'前锋',32,'182','Tigres UANL',1029.6,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (826,32,'Maximiliano Javier Araujo',NULL,'中场',26,'176','Sporting CP',1511.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (827,32,'Federico Sebastian Vinas',NULL,'前锋',28,'181','Real Oviedo',1176.99,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (828,32,'Joaquin Piquerez',NULL,'中场',28,'185','SE Palmeiras',907.43,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (829,32,'Nestor Fernando Muslera',NULL,'门将',40,'190','Estudiantes LP',920.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (830,32,'Santiago Ignacio Bueno',NULL,'后卫',28,'191','Wolverhampton Wanderers FC',748.65,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (831,32,'Juan Manuel Sanabria',NULL,'中场',26,'170','Real Salt Lake',836.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (832,32,'Radrigo Zalazar',NULL,'中场',27,'175','SC Braga',1816.24,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (833,33,'Brice Lauriche Samba',NULL,'门将',32,'187','Stade Rennais FC',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (834,33,'Malo Arthur Gusto',NULL,'后卫',23,'179','Chelsea FC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (835,33,'Lucas Digne',NULL,'后卫',33,'178','Aston Villa FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (836,33,'Dayotchanculle Oswald Upamecano',NULL,'后卫',28,'186','FC Bayern München',7000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (837,33,'Jules Olivier Kounde',NULL,'后卫',28,'178','FC Barcelona',6000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (838,33,'Emmanuel Boris Kone',NULL,'中场',25,'185','AS Roma',5952.78,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (839,33,'Masour Ousmane Dembele',NULL,'前锋',29,'179','Paris Saint-Germain',10000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (840,33,'Aurélien Djani Tchouameni',NULL,'中场',26,'188','Real Madrid C. F.',7000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (841,33,'Marcus Lilian Thuram',NULL,'前锋',29,'192','FC Internazionale Milano',6445.35,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (842,33,'Kylian Mbappe',NULL,'前锋',28,'180','Real Madrid C. F.',18000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (843,33,'Michael Akpovie Olise',NULL,'前锋',25,'184','FC Bayern München',15000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (844,33,'Bradley Jean-Manuel Essolisa Barcola',NULL,'前锋',24,'187','Paris Saint-Germain',6922.31,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (845,33,'N''golo Kante',NULL,'中场',35,'171','Fenerbahçe SK',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (846,33,'Adrien Thibault Marie Rabiot',NULL,'中场',31,'191','AC Milan',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (847,33,'Ibrahima Konate',NULL,'后卫',27,'194','Liverpool FC',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (848,33,'Mike Peterson Maignan',NULL,'门将',31,'191','AC Milan',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (849,33,'William Alain André Gabriel Saliba',NULL,'后卫',25,'192','Arsenal FC',10000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (850,33,'Warren Marie Jean-Pierre Zaire-Emery',NULL,'中场',20,'176','Paris Saint-Germain',8000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (851,33,'Théo Bernard François Hernandez',NULL,'后卫',29,'184','Al Hilal SC',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (852,33,'Désiré Nonka-Maho Doue',NULL,'前锋',21,'182','Paris Saint-Germain',12000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (853,33,'Lucas Francois Bernard Hernandez',NULL,'后卫',30,'184','Paris Saint-Germain',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (854,33,'Jean-Philippe Mateta',NULL,'前锋',29,'192','Crystal Palace FC',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (855,33,'Robin François Philippe Risser',NULL,'门将',22,'193','RC Lens',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (856,33,'Mathis Rayan Cherki',NULL,'中场',23,'180','Manchester City FC',9000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (857,33,'Maghnes Akliouche',NULL,'中场',24,'183','AS Monaco',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (858,33,'Maxence Guy Lacroix',NULL,'后卫',26,'192','Crystal Palace FC',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (859,34,'Yehvann Djibril Victor Diouf',NULL,'门将',27,'188','OGC Nice',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (860,34,'Mamadou Sarr',NULL,'后卫',21,'194','Chelsea FC',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (861,34,'Kalidou Koulibaly',NULL,'后卫',35,'186','Al Hilal SC',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (862,34,'Abdoulaye Seck',NULL,'后卫',34,'192','Maccabi Haifa FC',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (863,34,'Idrissa Gana Gueye',NULL,'中场',37,'174','Everton FC',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (864,34,'Ismaila Pathe Ciss',NULL,'中场',32,'186','Rayo Vallecano',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (865,34,'Assane Diao',NULL,'前锋',21,'185','Como',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (866,34,'Lamine Camara',NULL,'中场',22,'174','AS Monaco',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (867,34,'Ahmadou Bamba Mbacke Dieng',NULL,'前锋',26,'178','FC Lorient',2084.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (868,34,'Sadio Mane',NULL,'前锋',34,'175','Al Nassr FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (869,34,'Nicolas Jackson',NULL,'前锋',25,'187','FC Bayern München',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (870,34,'Pape Cherif Ndiaye',NULL,'前锋',30,'190','Samsunspor',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (871,34,'Iliman Cheikh Baroy Ndiaye',NULL,'前锋',26,'180','Everton FC',5500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (872,34,'Ismail Joshua Jakobs',NULL,'后卫',27,'184','Galatasaray SK',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (873,34,'Krepin Diatta',NULL,'后卫',27,'173','AS Monaco',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (874,34,'Edouard Osoque Mendy',NULL,'门将',34,'194','Al Ahli FC',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (875,34,'Pape Matar Sarr',NULL,'中场',24,'185','Tottenham Hotspur FC',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (876,34,'Ismaila Sarr',NULL,'前锋',28,'185','Crystal Palace FC',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (877,34,'Moussa Niakhate',NULL,'后卫',30,'190','Olympique Lyonnais',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (878,34,'Ibrahim Mbaye',NULL,'前锋',18,'175','Paris Saint-Germain',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (879,34,'Habib Mbacke Diarra',NULL,'中场',22,'178','Sunderland AFC',740.49,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (880,34,'Bara Sapoko Ndiaye',NULL,'中场',19,'180','FC Bayern München',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (881,34,'Mory Diaw',NULL,'门将',33,'197','Le Havre AC',90.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (882,34,'Antoine Alpha Mendy',NULL,'后卫',22,'187','OGC Nice',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (883,34,'El Hadji Malick Diouf',NULL,'后卫',22,'177','West Ham United FC',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (884,34,'Pape Alassane Gueye',NULL,'中场',27,'189','Villarreal CF',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (885,35,'Talib Raheem Fahad Talib',NULL,'门将',32,'192','Al Talaba SC',419.15,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (886,35,'Ghareeb Solaka Rebin Sulaka',NULL,'后卫',34,'193','Port FC',313.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (887,35,'Haydar Hussein Hussein',NULL,'后卫',24,'182','Pogo ń  Szczecin',494.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (888,35,'Tahseen Abd Zaid Zaid',NULL,'后卫',25,'187','Pakhtakor Tashkent FK',246.66,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (889,35,'Hashim Rahman Akam Hashim',NULL,'后卫',28,'184','Al Zawra''a SC',580.29,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (890,35,'Younus Hashim Munaf Younus',NULL,'后卫',30,'184','Al Shorta SC',227.88,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (891,35,'Wali Faeq Youssef Amyn',NULL,'中场',23,'172','AEK Larnaca FC',793.32,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (892,35,'Bayesh Kamil Ibrahim Bayesh',NULL,'中场',26,'180','Al Dhafra SCC',333.97,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (893,35,'Ibrahim Karim Ali Alhamadi',NULL,'前锋',24,'187','Luton Town FC',499.75,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (894,35,'Ali Kadhim Mohanad Ali',NULL,'前锋',26,'183','Dibba FC',463.13,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (895,35,'Ihab Ahmed Ahmed',NULL,'前锋',23,'183','Nashville SC',585.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (896,35,'Hasan Hachim Jalal Hassan',NULL,'门将',35,'188','Al Zawra''a SC',317.66,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (897,35,'Yousif Hashim Ali Yousif',NULL,'前锋',30,'180','Al Talaba SC',227.55,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (898,35,'Aamar Iqbal Zidane',NULL,'中场',23,'183','FC Utrecht',448.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (899,35,'Hasan Maknazi Ahmed Maknazi',NULL,'后卫',25,'183','Al Karma SC',682.9,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (900,35,'Fouad Aboud Amir Alammari',NULL,'中场',29,'180','KS Cracovia',758.18,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (901,35,'Jasim Elaibi Ali Jasim',NULL,'前锋',22,'178','Al Najmah SC',456.43,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (902,35,'Hussein Ghadhban Aymen',NULL,'前锋',30,'190','Al Karma SC',787.25,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (903,35,'Yakob William Kevin Yakob',NULL,'中场',26,'180','Aarhus GF',224.15,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (904,35,'Hazar Anwar Aimar',NULL,'中场',24,'180','Sarpsborg 08 FF',623.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (905,35,'Jabbar Hussein Marko Farji',NULL,'前锋',22,'185','Venezia FC',607.38,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (906,35,'Basil Fadhil Ahmed',NULL,'门将',30,'184','Al Shorta SC',199.7,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (907,35,'Ghazi Salih Merchas',NULL,'后卫',27,'173','FC Viktoria Plze ň',617.82,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (908,35,'Ismael Khaleel Zaid Ismael',NULL,'中场',24,'185','Al Talaba SC',584.96,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (909,35,'Saadoon Abbood Mustafa',NULL,'后卫',25,'181','Al Shorta SC',321.95,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (910,35,'Dhia Jirjis Frans',NULL,'后卫',33,'182','Persib Bandung',571.42,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (911,36,'Ørjan Haskjold Nyland',NULL,'门将',36,'192','Sevilla FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (912,36,'Morten Thorsby',NULL,'中场',30,'188','US Cremonese',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (913,36,'Kristoffer Vassbakk Köpp Ajer',NULL,'后卫',28,'198','Brentford FC',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (914,36,'Leo Skiri Ostigard',NULL,'后卫',27,'183','Genoa CFC',282.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (915,36,'David Møller Moller Wolfe',NULL,'后卫',24,'185','Wolverhampton Wanderers FC',365.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (916,36,'Patrick Berg',NULL,'中场',29,'178','FK Bodø/Glimt',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (917,36,'Alexander Sorloth',NULL,'前锋',31,'196','Atlético De Madrid',859.95,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (918,36,'Sander Gard Bolin Berge',NULL,'中场',28,'195','Fulham FC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (919,36,'Erling Braut Haaland',NULL,'前锋',26,'195','Manchester City FC',20000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (920,36,'Martín Odegaard',NULL,'中场',28,'178','Arsenal FC',677.71,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (921,36,'Jørgen Strand Strand Larsen',NULL,'前锋',26,'193','Crystal Palace FC',949.9,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (922,36,'Sander Tangvik',NULL,'门将',24,'193','Hamburger SV',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (923,36,'Egil Selvik',NULL,'门将',29,'187','Watford FC',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (924,36,'Fredrik Aursnes',NULL,'中场',31,'181','SL Benfica',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (925,36,'Fredrik André Bjorkan',NULL,'后卫',28,'180','FK Bodø/Glimt',960.89,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (926,36,'Marcus Holmgren Holmgren Pedersen',NULL,'后卫',26,'184','Torino FC',706.41,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (927,36,'Torbjørn Lysaker Heggem',NULL,'后卫',27,'192','Bologna FC',1300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (928,36,'Kristian Thorstvedt',NULL,'中场',27,'189','US Sassuolo',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (929,36,'Thelonious Gerard Aasgaard',NULL,'中场',24,'188','Rangers FC',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (930,36,'Antonio Eromonsele Nordby Nusa',NULL,'前锋',21,'183','RB Leipzig',3200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (931,36,'Andreas Rædergård Schjelderup',NULL,'中场',22,'177','SL Benfica',822.24,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (932,36,'Oscar Bobb',NULL,'中场',23,'177','Fulham FC',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (933,36,'Jens Petter Hauge',NULL,'中场',27,'184','FK Bodø/Glimt',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (934,36,'Sondre Klingen Langas',NULL,'后卫',25,'190','Derby County FC',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (935,36,'Henrik Sælebakke Falchener',NULL,'后卫',23,'194','Viking Stavanger',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (936,36,'Julian Ryerson',NULL,'前锋',29,'186','Borussia Dortmund',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (937,37,'Juan Agustín Musso',NULL,'门将',32,'193','Atlético De Madrid',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (938,37,'Marcos Nicolás Senesi',NULL,'后卫',29,'185','AFC Bournemouth',14083.31,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (939,37,'Nicolás Alejandro Tagliafico',NULL,'后卫',34,'172','Olympique Lyonnais',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (940,37,'Gonzalo Ariel Montiel',NULL,'后卫',29,'175','CA River Plate',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (941,37,'Leandro Daniel Paredes',NULL,'中场',32,'182','CA Boca Juniors',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (942,37,'Lisandro Martinez',NULL,'后卫',28,'175','Manchester United FC',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (943,37,'Rodrigo Javier De Paul',NULL,'中场',32,'178','Inter Miami CF',1400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (944,37,'Valentin Barco',NULL,'中场',22,'172','RC Strasbourg',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (945,37,'Julián Alvarez',NULL,'前锋',26,'170','Atlético De Madrid',10000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (946,37,'Lionel Andrés Messi',NULL,'前锋',39,'170','Inter Miami CF',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (947,37,'Giovani Lo Celso',NULL,'中场',30,'177','Real Betis',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (948,37,'Geronimo Rulli',NULL,'门将',34,'189','Olympique Marseille',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (949,37,'Cristian Gabriel Romero',NULL,'后卫',28,'185','Tottenham Hotspur FC',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (950,37,'Exequiel Alejandro Palacios',NULL,'中场',28,'177','Bayer 04 Leverkusen',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (951,37,'Nicolas Ivan Gonzalez',NULL,'中场',28,'180','Atlético De Madrid',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (952,37,'Thiago Ezequiel Almada',NULL,'前锋',25,'171','Atlético De Madrid',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (953,37,'Giuliano Simeone',NULL,'前锋',24,'174','Atlético De Madrid',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (954,37,'Nicolas Paz',NULL,'前锋',22,'185','Como',9112.67,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (955,37,'Nicolas Hernan Gonzalo Otamendi',NULL,'后卫',38,'182','SL Benfica',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (956,37,'Alexis Mac Allister',NULL,'中场',28,'176','Liverpool FC',7000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (957,37,'Jose Manuel Alberto Lopez',NULL,'前锋',26,'190','SE Palmeiras',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (958,37,'Lautaro Javier Martinez',NULL,'前锋',29,'175','FC Internazionale Milano',8500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (959,37,'Damián Emiliano Martinez',NULL,'门将',34,'195','Aston Villa FC',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (960,37,'Enzo Jeremías Fernandez',NULL,'中场',25,'178','Chelsea FC',9000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (961,37,'Facundo Axel Medina',NULL,'后卫',27,'184','Olympique Marseille',1800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (962,37,'Nahuel Molina',NULL,'后卫',28,'179','Atlético De Madrid',10557.97,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (963,38,'Melvin Feycal Mastil',NULL,'门将',26,'194','FC Stade Nyonnais',30.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (964,38,'Aissa Mandi',NULL,'后卫',35,'184','Lille OSC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (965,38,'Achref Abada',NULL,'后卫',27,'185','USM Alger',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (966,38,'Mohamed Amine Tougai',NULL,'后卫',26,'186','Espérance De Tunisie',130.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (967,38,'Zineddine Belaid',NULL,'后卫',27,'186','JS Kabylie',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (968,38,'Ramiz Larbi Zerrouki',NULL,'中场',28,'183','FC Twente',650.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (969,38,'Riyad Karim Mahrez',NULL,'前锋',35,'179','Al Ahli FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (970,38,'Houssem-Eddine Chaabane Aouar',NULL,'中场',28,'175','Al Ittihad',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (971,38,'Amine Ferid Gouiri',NULL,'前锋',26,'180','Olympique Marseille',632.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (972,38,'Fares Chaibi',NULL,'中场',24,'183','Eintracht Frankfurt',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (973,38,'Anis Hadj Moussa',NULL,'前锋',24,'176','Feyenoord Rotterdam',2300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (974,38,'Ahmed Nadhir Benbouali',NULL,'前锋',26,'190','Györi ETO FC',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (975,38,'Jaouen Djimmy Hadjam',NULL,'后卫',23,'185','BSC Young Boys',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (976,38,'Hicham Boudaoui',NULL,'中场',27,'175','OGC Nice',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (977,38,'Rayan Ait-Nouri',NULL,'后卫',25,'180','Manchester City FC',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (978,38,'Oussama Benbot',NULL,'门将',32,'188','USM Alger',85.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (979,38,'Rafik Belghali',NULL,'后卫',24,'180','Hellas Verona FC',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (980,38,'Mohammed Elamine Amoura',NULL,'前锋',26,'170','VfL Wolfsburg',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (981,38,'Nabil Bentaleb',NULL,'中场',32,'189','Lille OSC',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (982,38,'Adil Boulbina',NULL,'前锋',23,'183','Al Duhail SC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (983,38,'Selmane Rami Bensebaini',NULL,'后卫',31,'187','Borussia Dortmund',1055.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (984,38,'Ibrahim Maza',NULL,'中场',21,'180','Bayer 04 Leverkusen',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (985,38,'Luca Zinedine Zidane',NULL,'门将',28,'183','Granada CF',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (986,38,'Yassine Titraoui',NULL,'中场',23,'180','Sporting Charleroi',481.29,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (987,38,'Fares Ghedjemis',NULL,'前锋',24,'183','Frosinone',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (988,38,'Samir Sophian Chergui',NULL,'后卫',27,'185','Paris FC',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (989,39,'Alexander Schlager',NULL,'门将',30,'188','FC Red Bull Salzburg',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (990,39,'David Leopold Affengruber',NULL,'后卫',25,'185','Elche CF',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (991,39,'Kevin Danso',NULL,'后卫',28,'190','Tottenham Hotspur FC',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (992,39,'Xaver Schlager',NULL,'中场',29,'174','RB Leipzig',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (993,39,'Stefan Posch',NULL,'后卫',29,'188','1. FSV Mainz 05',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (994,39,'Nicolas Seiwald',NULL,'中场',25,'179','RB Leipzig',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (995,39,'Marko Arnautovic',NULL,'前锋',37,'192','FK Crvena Zvezda',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (996,39,'David Alaba',NULL,'后卫',34,'180','Real Madrid C. F.',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (997,39,'Marcel Sabitzer',NULL,'中场',32,'178','Borussia Dortmund',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (998,39,'Florian Grillitsch',NULL,'中场',31,'186','SC Braga',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (999,39,'Michael Gregoritsch',NULL,'前锋',32,'193','FC Augsburg',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1000,39,'Florian Wiegele',NULL,'门将',25,'205','FC Viktoria Plze ň',220.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1001,39,'Patrick Pentz',NULL,'门将',29,'183','Brøndby IF',220.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1002,39,'Saša Kalajdzic',NULL,'前锋',29,'200','LASK Linz',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1003,39,'Philipp Lienhart',NULL,'后卫',30,'189','SC Freiburg',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1004,39,'Phillip Mwene',NULL,'后卫',32,'170','1. FSV Mainz 05',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1005,39,'Carney Chibueze Chukwuemeka',NULL,'中场',23,'187','Borussia Dortmund',986.32,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1006,39,'Romano Schmid',NULL,'中场',26,'168','SV Werder Bremen',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1007,39,'Dejan Ljubicic',NULL,'中场',29,'187','FC Schalke 04',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1008,39,'Konrad Laimer',NULL,'中场',29,'180','FC Bayern München',3200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1009,39,'Patrick Wimmer',NULL,'前锋',25,'182','VfL Wolfsburg',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1010,39,'Alexander Prass',NULL,'中场',25,'180','TSG Hoffenheim',900.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1011,39,'Marco Friedl',NULL,'后卫',28,'187','SV Werder Bremen',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1012,39,'Paul Wanner',NULL,'中场',21,'185','PSV Eindhoven',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1013,39,'Michael Svoboda',NULL,'后卫',28,'195','Venezia FC',90.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1014,39,'Alessandro Andre Schoepf',NULL,'中场',32,'178','Wolfsberger AC',1025.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1015,40,'Mo''ien Hasan Yazeed Abulaila',NULL,'门将',33,'188','Al Hussein SC',232.49,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1016,40,'Ali Hasan Mohammad',NULL,'后卫',31,'179','Al Karma SC',371.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1017,40,'Mousa Musallam Abdallah Nasib',NULL,'后卫',32,'184','Al Zawra''a SC',433.31,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1018,40,'Ali Mohammad Husam Abudahab',NULL,'后卫',26,'186','Al Faisaly SC',386.86,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1019,40,'Mousa Mahmoud Yazan Alarab',NULL,'后卫',30,'185','FC Seoul',195.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1020,40,'Rasem Adel Amer Jamous',NULL,'中场',24,'177','Al Zawra''a SC',237.25,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1021,40,'Faisal Yousef Mohammad',NULL,'前锋',29,'170','Raja Casablanca',459.81,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1022,40,'Mahmoud Ali Noor Alrawabdeh',NULL,'中场',29,'182','Selangor FC',247.74,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1023,40,'Iyad Ali Ali Olwan',NULL,'前锋',26,'182','Al Sailiya SC',437.17,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1024,40,'Mohammad Mousa Mousa Altamari',NULL,'前锋',29,'176','Stade Rennais FC',601.26,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1025,40,'Burhan Shehadeh Odeh Fakhoury',NULL,'前锋',21,'180','Pyramids FC',288.92,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1026,40,'Zaid Khaleel Nour Baniateyah',NULL,'门将',33,'179','Al Faisaly SC',190.91,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1027,40,'Nayef Ahmad Mahmoud Almardi',NULL,'前锋',33,'173','Al Hussein SC',188.09,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1028,40,'Ayed Fadel Rajaei Ayed',NULL,'中场',33,'175','Al Hussein SC',423.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1029,40,'Mohammad Sami Ibrahim',NULL,'中场',26,'175','Al Karma SC',498.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1030,40,'Majed Jamil Mohammad Abualnadi',NULL,'后卫',25,'185','Selangor FC',686.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1031,40,'Amer Saleem Saleem',NULL,'后卫',34,'187','Al Hussein SC',550.12,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1032,40,'Ahmed Mohammad Mohammad',NULL,'中场',21,'182','Al Hussein SC',383.01,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1033,40,'Ahmad Salameh Saed',NULL,'后卫',29,'186','Al Hussein SC',687.18,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1034,40,'Mahmoud Saleh Mohannad Abutaha',NULL,'中场',23,'173','Al-Quwa Al-Jawiya',615.1,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1035,40,'Mahmoud Ahmed Nizar Alrashdan',NULL,'中场',27,'183','Qatar SC',581.9,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1036,40,'Ra''ed Mahmoud Abdallah Alfakhori',NULL,'门将',26,'190','Al Wahdat SC',398.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1037,40,'Manel Farhan Ehsan Haddad',NULL,'后卫',32,'174','Al Hussein SC',222.12,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1038,40,'Ahmad Ali Ali Azaizeh',NULL,'前锋',22,'178','Al Shabab FC',237.4,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1039,40,'Ratib Mohammad Mohammad Aldaoud',NULL,'中场',34,'185','Al Wahdat SC',536.83,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1040,40,'Said Ghazi Anas Badawi',NULL,'后卫',29,'174','Al Faisaly SC',339.37,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1041,41,'Diogo Diogo Costa',NULL,'门将',27,'188','FC Porto',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1042,41,'SEMEDONélson Nelson',NULL,'后卫',33,'179','Fenerbahçe SK',2671.16,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1043,41,'Rúben Ruben Dias',NULL,'后卫',29,'187','Manchester City FC',5907.52,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1044,41,'Tomás Tomas Araujo',NULL,'后卫',24,'187','SL Benfica',5184.4,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1045,41,'Diogo Diogo Dalot',NULL,'后卫',27,'184','Manchester United FC',5742.35,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1046,41,'Luiz Matheus',NULL,'中场',28,'183','Manchester City FC',3640.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1047,41,'Ronaldo Cristiano Ronaldo',NULL,'前锋',41,'185','Al Nassr FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1048,41,'Miguel Bruno',NULL,'中场',32,'183','Manchester United FC',2755.64,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1049,41,'RAMOSGonçalo Goncalo',NULL,'前锋',25,'185','Paris Saint-Germain',6103.19,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1050,41,'Bernardo Bernardo Silva',NULL,'中场',32,'173','Manchester City FC',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1051,41,'João Joao Felix',NULL,'前锋',27,'179','Al Nassr FC',1743.07,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1052,41,'Pedro Jose Sa',NULL,'门将',33,'192','Wolverhampton Wanderers FC',5827.94,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1053,41,'Renato Renato Veiga',NULL,'后卫',23,'188','Villarreal CF',4977.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1054,41,'Gonçalo Goncalo Inacio',NULL,'后卫',25,'185','Sporting CP',2097.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1055,41,'Pedro Joao Neves',NULL,'中场',22,'171','Paris Saint-Germain',14000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1056,41,'António Francisco Trincao',NULL,'前锋',27,'184','Sporting CP',2040.02,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1057,41,'Alexandre Rafael Leao',NULL,'前锋',27,'188','AC Milan',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1058,41,'Pedro Pedro Neto',NULL,'前锋',26,'174','Chelsea FC',2909.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1059,41,'Manuel Goncalo',NULL,'前锋',30,'179','Real Sociedad',1718.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1060,41,'Pedro Joao Cancelo',NULL,'后卫',32,'173','FC Barcelona',2650.02,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1061,41,'Diogo Ruben',NULL,'中场',29,'183','Al Hilal SC',3974.69,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1062,41,'Tiago Rui Silva',NULL,'门将',32,'191','Sporting CP',2059.69,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1063,41,'Vitor Vitinha',NULL,'中场',26,'170','Paris Saint-Germain',14000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1064,41,'Samuel Samu Costa',NULL,'后卫',26,'185','RCD Mallorca',2666.05,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1065,41,'Alexandre Nuno',NULL,'后卫',24,'177','Paris Saint-Germain',5622.04,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1066,41,'Francisco Francisco Conceicao',NULL,'前锋',24,'166','Juventus FC',5598.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1067,42,'Lionel Nzau Mpasi',NULL,'门将',32,'182','Le Havre AC',40.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1068,42,'Wan Wan-Bissaka',NULL,'后卫',29,'183','West Ham United FC',412.26,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1069,42,'Steve Nkanu Kapuadi',NULL,'后卫',28,'196','Widzew Ł ód ź',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1070,42,'Axel Tuanzebe',NULL,'后卫',29,'188','Burnley FC',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1071,42,'Dylan Buduka Batubinsika',NULL,'后卫',30,'185','AEL FC',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1072,42,'Ngal’ayel Mukau',NULL,'中场',22,'186','Lille OSC',1500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1073,42,'Nathanaël Mbuku',NULL,'中场',24,'170','Montpellier HSC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1074,42,'Samuel Alain Moutoussamy',NULL,'中场',30,'176','Atromitos FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1075,42,'Kibambe Brian Cipenga',NULL,'前锋',28,'172','CD Castellón',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1076,42,'Theo Mbulofeko Batombo Bongonda',NULL,'中场',31,'176','FC Spartak Moscow',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1077,42,'Gaël Roméo Kakuta',NULL,'前锋',35,'174','AEL FC',550.37,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1078,42,'Joris Kayembe',NULL,'后卫',32,'180','KRC Genk',234.05,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1079,42,'Meschack Lina Elia',NULL,'前锋',29,'173','Alanyaspor',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1080,42,'Noah Junior Sadiki',NULL,'中场',22,'165','Sunderland AFC',3500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1081,42,'Tshibola Tshibola',NULL,'中场',31,'184','Kilmarnock FC',441.68,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1082,42,'Timothy Bruce Munzoko Fayulu',NULL,'门将',27,'192','FC Noah',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1083,42,'Cedric Bakambu',NULL,'前锋',35,'182','Real Betis',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1084,42,'Charles Monginda Pickel',NULL,'中场',29,'187','RCD Espanyol',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1085,42,'Mayele Fiston Mayele',NULL,'前锋',32,'185','Pyramids FC',533.97,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1086,42,'Yoane Wissa',NULL,'前锋',30,'176','Newcastle United FC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1087,42,'Matthieu Luka Epolo',NULL,'门将',21,'183','Standard Liège',800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1088,42,'Mangulu Chancel Mbemba',NULL,'后卫',32,'182','Lille OSC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1089,42,'Simon Bokote Banza',NULL,'前锋',30,'189','Al Jazira',1100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1090,42,'Gédéon Tchingoma Kyatengwa Kalulu',NULL,'后卫',29,'178','Aris Limassol FC',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1091,42,'Edo Kayembe Kayembe',NULL,'中场',28,'183','Watford FC',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1092,42,'Arthur Fuka Masuaku',NULL,'后卫',33,'179','RC Lens',511.46,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1093,43,'Utkir Yusupov',NULL,'门将',35,'185','PFC Navbahor Namangan',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1094,43,'Abdukodir Khusanov',NULL,'后卫',22,'186','Manchester City FC',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1095,43,'Khojiakbar Alijonov',NULL,'后卫',29,'180','Pakhtakor Tashkent FK',130.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1096,43,'Farrukh Sayfiev',NULL,'后卫',35,'183','FK Neftchi Farg''ona',22.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1097,43,'Rustamjon Ashurmatov',NULL,'后卫',30,'186','Esteghlal Tehran FC',75.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1098,43,'Akmal Mozgovoy',NULL,'中场',27,'180','Pakhtakor Tashkent FK',140.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1099,43,'Otabek Shukurov',NULL,'中场',30,'183','Baniyas Club',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1100,43,'Jamshid Iskanderov',NULL,'中场',33,'171','FK Neftchi Farg''ona',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1101,43,'Odiljon Xamrobekov',NULL,'中场',30,'180','Tractor Sazi Tabriz FC',100.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1102,43,'Ruslanbek Jiyanov',NULL,'中场',25,'176','PFC Navbahor Namangan',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1103,43,'Oston Urunov',NULL,'中场',26,'181','Persepolis FC',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1104,43,'Abduvakhid Nematov',NULL,'门将',25,'182','Nasaf Qarshi FC',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1105,43,'Sherzod Nasrullaev',NULL,'后卫',28,'183','Pakhtakor Tashkent FK',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1106,43,'Eldor Shomurodov',NULL,'前锋',31,'190','Ba ş ak ş ehir FK',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1107,43,'Umarbek Eshmurodov',NULL,'后卫',34,'185','Nasaf Qarshi FC',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1108,43,'Botirali Ergashev',NULL,'门将',31,'189','FK Neftchi Farg''ona',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1109,43,'Dostonbek Khamdamov',NULL,'中场',30,'178','Pakhtakor Tashkent FK',90.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1110,43,'Abdulla Abdullaev',NULL,'后卫',29,'181','Dibba FC',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1111,43,'Azizjon Ganiev',NULL,'中场',28,'178','Al Bataeh Club',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1112,43,'Azizbek Amonov',NULL,'前锋',29,'181','FK Dinamo Samarkand',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1113,43,'Igor Sergeev',NULL,'前锋',33,'185','Persepolis FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1114,43,'Abbosbek Fayzullaev',NULL,'中场',23,'167','Ba ş ak ş ehir FK',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1115,43,'Sherzod Esanov',NULL,'中场',23,'190','FK Buxoro',45.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1116,43,'Behruzjon Karimov',NULL,'后卫',19,'172','Surkhon FK',35.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1117,43,'Avazbek Ulmasaliyev',NULL,'后卫',26,'187','OKMK FK',50.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1118,43,'Jakhongir Urozov',NULL,'后卫',22,'190','FK Dinamo Samarkand',60.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1119,44,'David Ospina',NULL,'门将',38,'183','Atlético Nacional',793.41,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1120,44,'Daniel Munoz',NULL,'后卫',30,'180','Crystal Palace FC',1891.82,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1121,44,'Jhon Janer Lucumi',NULL,'后卫',28,'187','Bologna FC',1928.94,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1122,44,'Santiago Arias',NULL,'后卫',34,'177','CA Independiente',1622.34,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1123,44,'Kevin Duvan Castano',NULL,'中场',26,'179','CA River Plate',1248.03,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1124,44,'Richard Rios',NULL,'中场',26,'185','SL Benfica',2531.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1125,44,'Luis Fernando Diaz',NULL,'前锋',29,'179','FC Bayern München',5000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1126,44,'Jorge Andres Carrascal',NULL,'中场',28,'180','CR Flamengo',1220.5,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1127,44,'Jhon Andrés Cordoba',NULL,'前锋',33,'186','FC Krasnodar',1691.08,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1128,44,'James David Rodriguez',NULL,'中场',35,'181','Minnesota United FC',830.45,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1129,44,'Jhon Adolfo Arias',NULL,'中场',29,'168','SE Palmeiras',2476.71,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1130,44,'Camilo Andres Vargas',NULL,'门将',37,'183','Atlas FC',1781.6,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1131,44,'Yerry Fernando Mina',NULL,'后卫',32,'195','Cagliari',2601.97,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1132,44,'Gustavo Adolfo Puerta',NULL,'后卫',23,'173','Racing Santander',1777.46,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1133,44,'Juan Camilo Portilla',NULL,'中场',28,'181','Athletico Paranaense',1507.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1134,44,'Jefferson Andrés Lerma',NULL,'中场',32,'180','Crystal Palace FC',2702.18,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1135,44,'Johan Andrés Mojica',NULL,'后卫',34,'184','RCD Mallorca',1785.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1136,44,'Willer Emilio Ditta',NULL,'后卫',28,'179','CF Cruz Azul',745.26,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1137,44,'Juan Camilo Hernandez',NULL,'前锋',27,'176','Real Betis',1489.92,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1138,44,'Juan Fernando Quintero',NULL,'中场',33,'167','CA River Plate',1265.48,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1139,44,'Jaminton Leandro Campaz',NULL,'前锋',26,'166','CA Rosario Central',550.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1140,44,'Deiver Machado',NULL,'后卫',33,'173','FC Nantes',2590.55,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1141,44,'Davinson Sanchez',NULL,'后卫',30,'188','Galatasaray SK',1497.93,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1142,44,'Álvaro David Montero',NULL,'门将',31,'201','CA Vélez Sarsfield',814.34,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1143,44,'Luis Javier Suarez',NULL,'前锋',29,'179','Sporting CP',2033.39,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1144,44,'Carlos Andrés Gomez',NULL,'前锋',24,'170','CR Vasco Da Gama',1716.56,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1145,45,'Jordan Lee Pickford',NULL,'门将',32,'185','Everton FC',1300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1146,45,'Ezri Ngoyo Konsa',NULL,'后卫',29,'180','Aston Villa FC',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1147,45,'Nico Oreilly',NULL,'后卫',21,'177','Manchester City FC',6744.36,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1148,45,'Declan Rice',NULL,'中场',27,'185','Arsenal FC',12000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1149,45,'John Stones',NULL,'后卫',32,'188','Manchester City FC',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1150,45,'Keaninkin Marc-Isreal Guehi',NULL,'后卫',26,'183','Manchester City FC',2609.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1151,45,'Bukayo Ayoyinka Saka',NULL,'前锋',25,'178','Arsenal FC',11000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1152,45,'Elliot Junior Anderson',NULL,'中场',24,'179','Nottingham Forest FC',7500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1153,45,'Harry Edward Kane',NULL,'前锋',33,'190','FC Bayern München',6000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1154,45,'Jude Victor William Bellingham',NULL,'中场',23,'183','Real Madrid C. F.',13000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1155,45,'Marcus Rashford',NULL,'前锋',29,'180','FC Barcelona',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1156,45,'Trevoh Tom Chalobah',NULL,'后卫',27,'192','Chelsea FC',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1157,45,'Dean Bradley Henderson',NULL,'门将',29,'188','Crystal Palace FC',2800.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1158,45,'Jordan Brian Henderson',NULL,'中场',36,'183','Brentford FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1159,45,'Daniel Johnson Burn',NULL,'后卫',34,'201','Newcastle United FC',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1160,45,'Kobbie Boateng Mainoo',NULL,'中场',21,'183','Manchester United FC',7000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1161,45,'Morgan Elliot Rogers',NULL,'中场',24,'187','Aston Villa FC',9000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1162,45,'Anthony Michael Gordon',NULL,'前锋',25,'182','Newcastle United FC',6500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1163,45,'George Arthur Watkins',NULL,'前锋',31,'180','Aston Villa FC',2191.66,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1164,45,'Azuka Tristan Madueke',NULL,'前锋',24,'182','Arsenal FC',2769.1,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1165,45,'Eberechi Oluchi Eze',NULL,'中场',28,'178','Arsenal FC',6500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1166,45,'Ivan Benjamin Elijah Toney',NULL,'前锋',30,'185','Al Ahli FC',2000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1167,45,'James Harrington Trafford',NULL,'门将',24,'197','Manchester City FC',2500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1168,45,'Reece Lewis James',NULL,'后卫',27,'180','Chelsea FC',6000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1169,45,'Tehuti Djed-Hotep Spence',NULL,'后卫',26,'184','Tottenham Hotspur FC',6546.97,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1170,45,'Jarell Amorin Quansah',NULL,'后卫',23,'190','Bayer 04 Leverkusen',4500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1171,46,'Dominik Livakovic',NULL,'门将',31,'188','GNK Dinamo Zagreb',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1172,46,'Josip Stanisic',NULL,'后卫',26,'186','FC Bayern München',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1173,46,'Marin Pongracic',NULL,'后卫',29,'193','ACF Fiorentina',650.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1174,46,'Joško Gvardiol',NULL,'后卫',24,'185','Manchester City FC',7000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1175,46,'Duje Caleta-Car',NULL,'后卫',30,'193','Real Sociedad',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1176,46,'Josip Sutalo',NULL,'后卫',26,'185','AFC Ajax',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1177,46,'Nikola Moro',NULL,'中场',28,'183','Bologna FC',700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1178,46,'Mateo Kovacic',NULL,'中场',32,'178','Manchester City FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1179,46,'Andrej Kramaric',NULL,'前锋',35,'177','TSG Hoffenheim',250.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1180,46,'Luka Modric',NULL,'中场',41,'172','AC Milan',350.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1181,46,'Ante Budimir',NULL,'前锋',35,'190','CA Osasuna',280.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1182,46,'Ivor Pandur',NULL,'门将',26,'187','Hull City FC',450.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1183,46,'Nikola Vlasic',NULL,'中场',29,'179','Torino FC',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1184,46,'Ivan Perisic',NULL,'前锋',37,'186','PSV Eindhoven',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1185,46,'Mario Pasalic',NULL,'中场',31,'188','Atalanta Bergamo',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1186,46,'Martin Baturina',NULL,'中场',23,'172','Como',3000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1187,46,'Petar Sucic',NULL,'中场',23,'183','FC Internazionale Milano',4000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1188,46,'Kristijan Jakic',NULL,'后卫',29,'181','FC Augsburg',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1189,46,'Toni Fruk',NULL,'中场',25,'177','HNK Rijeka',900.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1190,46,'Igor Matanovic',NULL,'前锋',23,'194','SC Freiburg',2200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1191,46,'Luka Sucic',NULL,'中场',24,'185','Real Sociedad',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1192,46,'Luka Vuskovic',NULL,'后卫',19,'193','Hamburger SV',6000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1193,46,'Dominik Kotarski',NULL,'门将',26,'190','FC København',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1194,46,'Marco Pasalic',NULL,'前锋',26,'177','Orlando City SC',650.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1195,46,'Martin Erlic',NULL,'后卫',28,'192','FC Midtjylland',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1196,46,'Petar Musa',NULL,'前锋',28,'190','FC Dallas',1200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1197,47,'Lawrence Ati Zigi',NULL,'门将',30,'188','FC St. Gallen',150.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1198,47,'Alidu Seidu',NULL,'后卫',26,'173','Stade Rennais FC',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1199,47,'Caleb Marfo Yirenkyi',NULL,'中场',20,'182','FC Nordsjælland',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1200,47,'Jonas Adjei Adjetey',NULL,'后卫',23,'188','VfL Wolfsburg',600.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1201,47,'Thomas Teye Partey',NULL,'中场',33,'185','Villarreal CF',200.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1202,47,'Abdul Mumin Mumin',NULL,'后卫',28,'188','Rayo Vallecano',424.19,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1203,47,'Abdul Fatawu Fatawu',NULL,'前锋',22,'177','Leicester City FC',755.53,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1204,47,'Kwasi Sibo',NULL,'中场',28,'183','Real Oviedo',140.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1205,47,'Jordan Pierre Ayew',NULL,'前锋',35,'182','Leicester City FC',180.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1206,47,'Brandon Michael Clarke Thomas-Asante',NULL,'前锋',28,'182','Coventry City FC',439.61,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1207,47,'Antoine Serlom Semenyo',NULL,'中场',26,'185','Manchester City FC',8000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1208,47,'Joseph Tetteh Anang',NULL,'门将',26,'190','St Patrick''s Athletic FC',35.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1209,47,'Christopher Bonsu Bonsu Baah',NULL,'前锋',22,'172','Al Qadsiah FC',764.91,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1210,47,'Gideon Mensah',NULL,'后卫',28,'178','AJ Auxerre',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1211,47,'Elisha Owusu',NULL,'中场',29,'182','AJ Auxerre',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1212,47,'Benjamin Asare',NULL,'门将',34,'188','Hearts Of Oak SC',10.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1213,47,'Abdul Rahman Rahman',NULL,'后卫',32,'179','PAOK Saloniki',558.25,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1214,47,'Jerome Opoku',NULL,'后卫',28,'197','Ba ş ak ş ehir FK',500.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1215,47,'Inaki Williams',NULL,'前锋',32,'186','Athletic Club',509.94,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1216,47,'Augustine Boakye',NULL,'中场',26,'178','AS Saint-Etienne',400.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1217,47,'Kojo Peprah Oppong',NULL,'后卫',22,'185','OGC Nice',1000.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1218,47,'Kamal Deen Sulemana',NULL,'前锋',24,'174','Atalanta Bergamo',1700.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1219,47,'Derrick Luckassen',NULL,'后卫',31,'188','Pafos FC',120.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1220,47,'Ernest Nuamah Nuamah',NULL,'前锋',23,'178','Olympique Lyonnais',396.35,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1221,47,'Prince Kwabena Adu',NULL,'前锋',23,'179','FC Viktoria Plze ň',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1222,47,'Marvin Elom Senaya',NULL,'后卫',25,'181','AJ Auxerre',300.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1223,48,'Luis Ricardo Mejia',NULL,'门将',35,'193','Club Nacional',1152.14,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1224,48,'Cesar Rodolfo Blackman',NULL,'后卫',28,'174','Š K Slovan Bratislava',392.77,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1225,48,'Jose Angel Cordoba',NULL,'后卫',25,'189','Norwich City FC',637.31,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1226,48,'Fidel Escobar',NULL,'后卫',31,'184','Deportivo Saprissa',709.91,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1227,48,'Edgardo Issac Farina',NULL,'后卫',25,'195','FC Pari Nizhny Novgorod',851.27,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1228,48,'Cristian Jesus Martinez',NULL,'中场',29,'170','Hapoel Kiryat Shmona FC',80.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1229,48,'Jose Luis Rodriguez',NULL,'中场',28,'180','FC Juárez',413.8,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1230,48,'Adalberto Eliecer Carrasquilla',NULL,'中场',28,'171','Pumas UNAM',796.69,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1231,48,'Tomas Abdiel Rodriguez',NULL,'前锋',27,'183','Deportivo Saprissa',639.83,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1232,48,'Ismael Diaz',NULL,'中场',29,'184','Club León',818.28,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1233,48,'Edgar Yoel Barcenas',NULL,'中场',33,'175','Mazatlán FC',581.82,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1234,48,'Cesar Jair Samudio',NULL,'门将',32,'189','CD Marathón',1167.85,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1235,48,'Jiovany Javier Ramos',NULL,'后卫',29,'188','Puerto Cabello CF',1115.83,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1236,48,'Carlos Miguel Harvey',NULL,'后卫',26,'184','Minnesota United FC',778.73,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1237,48,'Eric Javier Davis',NULL,'后卫',35,'180','CD Plaza Amador',433.09,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1238,48,'Andres Alberto Andrade',NULL,'后卫',28,'187','LASK Linz',322.98,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1239,48,'Jose Fajardo',NULL,'前锋',33,'184','CD Universidad Católica',366.6,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1240,48,'Cecilio Alfonso Waterman',NULL,'前锋',35,'180','CD Universidad De Concepción',881.62,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1241,48,'Alberto Abdiel Quintero',NULL,'中场',39,'165','CD Plaza Amador',840.2,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1242,48,'Anibal Casis Godoy',NULL,'中场',36,'184','San Diego FC',370.63,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1243,48,'Cesar Augusto Yanis',NULL,'中场',30,'160','CD Cobresal',954.72,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1244,48,'Orlando Mosquera',NULL,'门将',32,'191','Al Fayha FC',70.0,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1245,48,'Michael Amir Murillo',NULL,'后卫',30,'185','Be ş ikta ş  JK',783.02,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1246,48,'Azarías Emmanuel Londono',NULL,'前锋',25,'185','CD Universidad Católica',449.04,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1247,48,'Roderick Alonso Miller',NULL,'后卫',34,'190','Turan Tovuz',994.89,NOW());
INSERT INTO `player` (`id`,`nation_id`,`name`,`number`,`position`,`age`,`height`,`club`,`market_value`,`created_at`) VALUES (1248,48,'Jorge Abdiel Gutierrez',NULL,'后卫',28,'171','Deportivo La Guaira',809.78,NOW());

-- 表7 match 比赛（104 场）
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (1,1,'小组赛',1,2,2,0,'2026-06-11 19:00:00','Mexico City Stadium (Estadio Azteca)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (2,1,'小组赛',3,4,2,1,'2026-06-11 23:00:00','Guadalajara Stadium (Estadio Akron)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (3,2,'小组赛',5,6,1,1,'2026-06-12 19:00:00','Toronto Stadium (BMO Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (4,4,'小组赛',13,14,4,1,'2026-06-12 23:00:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (5,2,'小组赛',7,8,1,1,'2026-06-13 15:00:00','San Francisco Bay Area Stadium (Levi''s Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (6,3,'小组赛',9,10,1,1,'2026-06-13 18:00:00','New York New Jersey Stadium (MetLife Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (7,3,'小组赛',11,12,0,1,'2026-06-13 21:00:00','Boston Stadium (Gillette Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (8,4,'小组赛',15,16,2,0,'2026-06-13 23:59:00','Vancouver Stadium (BC Place)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (9,5,'小组赛',17,18,7,1,'2026-06-14 15:00:00','Philadelphia Stadium (Lincoln Financial Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (10,6,'小组赛',21,22,2,2,'2026-06-14 18:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (11,5,'小组赛',19,20,1,0,'2026-06-14 21:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (12,6,'小组赛',23,24,5,1,'2026-06-14 23:59:00','Monterrey Stadium (Estadio BBVA)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (13,8,'小组赛',29,30,0,0,'2026-06-15 15:00:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (14,7,'小组赛',25,26,1,1,'2026-06-15 18:00:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (15,8,'小组赛',31,32,1,1,'2026-06-15 21:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (16,7,'小组赛',27,28,2,2,'2026-06-15 23:59:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (17,9,'小组赛',33,34,3,1,'2026-06-16 15:00:00','New York New Jersey Stadium (MetLife Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (18,9,'小组赛',35,36,1,4,'2026-06-16 18:00:00','Boston Stadium (Gillette Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (19,10,'小组赛',37,38,3,0,'2026-06-16 21:00:00','Kansas City Stadium (Arrowhead Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (20,10,'小组赛',39,40,3,1,'2026-06-16 23:59:00','San Francisco Bay Area Stadium (Levi''s Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (21,11,'小组赛',41,42,1,1,'2026-06-17 15:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (22,12,'小组赛',45,46,4,2,'2026-06-17 18:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (23,12,'小组赛',47,48,1,0,'2026-06-17 21:00:00','Toronto Stadium (BMO Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (24,11,'小组赛',43,44,1,3,'2026-06-17 23:59:00','Mexico City Stadium (Estadio Azteca)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (25,1,'小组赛',1,3,1,0,'2026-06-18 15:00:00','Guadalajara Stadium (Estadio Akron)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (26,1,'小组赛',4,2,1,1,'2026-06-18 18:00:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (27,2,'小组赛',5,7,6,0,'2026-06-18 21:00:00','Vancouver Stadium (BC Place)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (28,2,'小组赛',8,6,4,1,'2026-06-18 23:59:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (29,3,'小组赛',9,11,3,0,'2026-06-19 15:00:00','Philadelphia Stadium (Lincoln Financial Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (30,3,'小组赛',12,10,0,1,'2026-06-19 18:00:00','Boston Stadium (Gillette Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (31,4,'小组赛',13,15,2,0,'2026-06-19 21:00:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (32,4,'小组赛',16,14,0,1,'2026-06-19 23:59:00','San Francisco Bay Area Stadium (Levi''s Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (33,5,'小组赛',17,19,2,1,'2026-06-20 15:00:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (34,5,'小组赛',20,18,0,0,'2026-06-20 18:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (35,6,'小组赛',21,23,5,1,'2026-06-20 21:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (36,6,'小组赛',24,22,0,4,'2026-06-20 23:59:00','Kansas City Stadium (Arrowhead Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (37,7,'小组赛',25,27,0,0,'2026-06-21 15:00:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (38,7,'小组赛',28,26,1,3,'2026-06-21 18:00:00','Vancouver Stadium (BC Place)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (39,8,'小组赛',29,31,4,0,'2026-06-21 21:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (40,8,'小组赛',32,30,2,2,'2026-06-21 23:59:00','Monterrey Stadium (Estadio BBVA)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (41,9,'小组赛',33,35,3,0,'2026-06-22 15:00:00','New York New Jersey Stadium (MetLife Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (42,9,'小组赛',36,34,3,2,'2026-06-22 18:00:00','Boston Stadium (Gillette Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (43,10,'小组赛',37,39,2,0,'2026-06-22 21:00:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (44,10,'小组赛',40,38,1,2,'2026-06-22 23:59:00','San Francisco Bay Area Stadium (Levi''s Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (45,11,'小组赛',41,43,5,0,'2026-06-23 15:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (46,11,'小组赛',44,42,1,0,'2026-06-23 18:00:00','Guadalajara Stadium (Estadio Akron)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (47,12,'小组赛',45,47,0,0,'2026-06-23 21:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (48,12,'小组赛',48,46,0,1,'2026-06-23 23:59:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (49,1,'小组赛',4,1,0,3,'2026-06-24 18:00:00','Mexico City Stadium (Estadio Azteca)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (50,1,'小组赛',2,3,1,0,'2026-06-24 18:00:00','Monterrey Stadium (Estadio BBVA)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (51,2,'小组赛',8,5,2,1,'2026-06-24 22:00:00','Vancouver Stadium (BC Place)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (52,2,'小组赛',6,7,3,1,'2026-06-24 22:00:00','Toronto Stadium (BMO Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (53,3,'小组赛',12,9,0,3,'2026-06-25 18:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (54,3,'小组赛',10,11,4,2,'2026-06-25 18:00:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (55,4,'小组赛',16,13,3,2,'2026-06-25 22:00:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (56,4,'小组赛',14,15,0,0,'2026-06-25 22:00:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (57,5,'小组赛',20,17,2,1,'2026-06-26 18:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (58,5,'小组赛',18,19,0,2,'2026-06-26 18:00:00','Philadelphia Stadium (Lincoln Financial Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (59,6,'小组赛',24,21,1,3,'2026-06-26 22:00:00','Kansas City Stadium (Arrowhead Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (60,6,'小组赛',22,23,1,1,'2026-06-26 22:00:00','San Francisco Bay Area Stadium (Levi''s Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (61,7,'小组赛',28,25,1,5,'2026-06-27 18:00:00','Vancouver Stadium (BC Place)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (62,7,'小组赛',26,27,1,1,'2026-06-27 18:00:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (63,8,'小组赛',32,29,0,1,'2026-06-27 22:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (64,8,'小组赛',30,31,0,0,'2026-06-27 22:00:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (65,9,'小组赛',36,33,1,4,'2026-06-26 18:00:00','Boston Stadium (Gillette Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (66,9,'小组赛',34,35,5,0,'2026-06-26 18:00:00','Toronto Stadium (BMO Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (67,10,'小组赛',40,37,1,3,'2026-06-27 22:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (68,10,'小组赛',38,39,3,3,'2026-06-27 22:00:00','Kansas City Stadium (Arrowhead Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (69,11,'小组赛',44,41,0,0,'2026-06-28 18:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (70,11,'小组赛',42,43,3,1,'2026-06-28 18:00:00','Guadalajara Stadium (Estadio Akron)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (71,12,'小组赛',48,45,0,2,'2026-06-28 22:00:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (72,12,'小组赛',46,47,2,1,'2026-06-28 22:00:00','Philadelphia Stadium (Lincoln Financial Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (73,NULL,'32强',2,5,0,1,'2026-06-29 12:00:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (74,NULL,'32强',9,22,2,1,'2026-06-29 23:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (75,NULL,'32强',17,14,1,1,'2026-06-30 02:30:00','Boston Stadium (Gillette Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (76,NULL,'32强',21,10,1,1,'2026-06-30 07:00:00','Monterrey Stadium (Estadio BBVA)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (77,NULL,'32强',19,36,1,2,'2026-06-30 23:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (78,NULL,'32强',33,23,3,0,'2026-07-01 03:00:00','New York New Jersey Stadium (MetLife Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (79,NULL,'32强',1,20,2,0,'2026-07-01 07:00:00','Mexico City Stadium (Estadio Azteca)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (80,NULL,'32强',45,42,2,1,'2026-07-01 22:00:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (81,NULL,'32强',25,34,3,2,'2026-07-02 02:00:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (82,NULL,'32强',13,6,2,0,'2026-07-02 06:00:00','San Francisco Bay Area Stadium (Levi''s Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (83,NULL,'32强',29,39,3,0,'2026-07-03 01:00:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (84,NULL,'32强',41,46,2,1,'2026-07-03 05:00:00','Toronto Stadium (BMO Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (85,NULL,'32强',8,38,2,0,'2026-07-03 09:00:00','Vancouver Stadium (BC Place)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (86,NULL,'32强',15,26,1,1,'2026-07-04 00:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (87,NULL,'32强',37,30,3,2,'2026-07-04 04:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (88,NULL,'32强',44,47,1,0,'2026-07-04 07:30:00','Kansas City Stadium (Arrowhead Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (89,NULL,'16强',14,33,0,1,'2026-07-04 21:00:00','Philadelphia Stadium (Lincoln Financial Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (90,NULL,'16强',5,10,0,3,'2026-07-04 23:00:00','Houston Stadium (NRG Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (91,NULL,'16强',9,36,1,2,'2026-07-05 20:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (92,NULL,'16强',1,45,2,3,'2026-07-06 01:00:00','Mexico City Stadium (Estadio Azteca)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (93,NULL,'16强',41,29,0,1,'2026-07-06 19:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (94,NULL,'16强',13,25,1,4,'2026-07-07 00:00:00','San Francisco Bay Area Stadium (Levi''s Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (95,NULL,'16强',37,26,3,2,'2026-07-07 16:00:00','Kansas City Stadium (Arrowhead Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (96,NULL,'16强',8,44,0,0,'2026-07-07 20:00:00','Seattle Stadium (Lumen Field)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (97,NULL,'8强',33,10,2,0,'2026-07-09 20:00:00','Boston Stadium (Gillette Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (98,NULL,'8强',29,25,2,1,'2026-07-10 19:00:00','Los Angeles Stadium (SoFi Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (99,NULL,'8强',36,45,1,2,'2026-07-11 21:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (100,NULL,'8强',37,8,3,1,'2026-07-12 01:00:00','Kansas City Stadium (Arrowhead Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (101,NULL,'半决赛',33,29,0,2,'2026-07-14 20:00:00','Dallas Stadium (AT&T Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (102,NULL,'半决赛',45,37,1,2,'2026-07-15 20:00:00','Atlanta Stadium (Mercedes-Benz Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (103,NULL,'季军赛',33,45,4,6,'2026-07-18 22:00:00','Miami Stadium (Hard Rock Stadium)',2,NOW());
INSERT INTO `match` (`id`,`group_id`,`stage`,`home_nation_id`,`away_nation_id`,`home_score`,`away_score`,`match_time`,`venue`,`status`,`created_at`) VALUES (104,NULL,'决赛',29,37,1,0,'2026-07-19 20:00:00','New York New Jersey Stadium (MetLife Stadium)',2,NOW());

-- 表9 goal 进球记录（射手榜，运动战+乌龙，不含点球大战）
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (1,16,1,9,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (1,9,1,67,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (2,85,4,59,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (2,58,3,67,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (2,70,3,80,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (3,155,6,21,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (3,113,5,78,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (4,354,14,7,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (4,332,13,31,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (4,332,13,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (4,349,14,73,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (4,319,13,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (5,189,8,17,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (5,184,8,90,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (6,245,10,21,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (6,215,9,32,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (7,290,12,28,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (8,381,15,27,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (8,372,15,75,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,439,17,6,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,450,18,21,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,431,17,38,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,423,17,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,426,17,47,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,434,17,68,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,442,17,78,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (9,423,17,88,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (10,524,21,50,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (10,559,22,57,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (10,544,21,64,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (10,561,22,88,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (11,483,19,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (12,590,23,7,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (12,581,23,30,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (12,602,24,43,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (12,589,23,59,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (12,591,23,84,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (12,590,23,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (14,658,26,19,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (14,653,26,66,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (15,784,31,41,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (15,826,32,80,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (16,713,28,7,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (16,699,27,32,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (16,713,28,54,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (16,684,27,64,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (17,842,33,66,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (17,844,33,82,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (17,842,33,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (17,878,34,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (18,919,36,29,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (18,902,35,39,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (18,919,36,43,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (18,914,36,76,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (18,887,35,90,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (19,946,37,17,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (19,946,37,60,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (19,946,37,76,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (20,1006,39,20,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (20,1023,40,50,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (20,1019,40,76,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (20,995,39,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (21,1055,41,6,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (21,1086,42,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (22,1153,45,12,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (22,1186,46,36,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (22,1153,45,42,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (22,1196,46,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (22,1154,45,47,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (22,1155,45,85,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (23,1199,47,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (24,1120,44,40,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (24,1114,43,60,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (24,1125,44,65,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (24,1139,44,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (25,7,1,50,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (26,96,4,6,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (26,30,2,83,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (27,113,5,16,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (27,114,5,29,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (27,114,5,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (27,129,5,64,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (27,182,7,75,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (27,114,5,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (28,191,8,74,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (28,199,8,84,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (28,191,8,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (28,192,8,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (28,156,6,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (29,217,9,23,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (29,217,9,36,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (29,215,9,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (30,245,10,2,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (31,385,15,11,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (31,328,13,43,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (32,361,14,2,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (33,476,19,30,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (33,442,17,68,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (33,442,17,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (35,539,21,5,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (35,539,21,17,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (35,531,21,47,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (35,531,21,54,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (35,583,23,59,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (35,544,21,89,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (36,561,22,4,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (36,564,22,31,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (36,560,22,69,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (36,564,22,83,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (38,718,28,15,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (38,661,26,58,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (38,660,26,67,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (38,657,26,82,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (39,747,29,10,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (39,749,29,21,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (39,749,29,24,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (39,785,31,49,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (40,760,30,21,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (40,826,32,44,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (40,820,32,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (40,780,30,61,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (41,842,33,14,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (41,842,33,54,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (41,839,33,66,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (42,926,36,43,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (42,919,36,48,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (42,876,34,53,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (42,919,36,58,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (42,876,34,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (43,946,37,38,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (43,946,37,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (44,1035,40,36,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (44,974,38,69,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (44,971,38,82,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (45,1047,41,6,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (45,1065,41,17,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (45,1047,41,39,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (45,1094,43,60,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (45,1057,41,87,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (46,1120,44,76,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (48,1181,46,54,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (49,20,1,55,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (49,16,1,61,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (49,8,1,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (50,38,2,63,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (51,199,8,46,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (51,191,8,57,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (51,128,5,76,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (52,149,6,29,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (52,157,7,34,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (52,166,7,42,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (52,156,6,82,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (53,215,9,7,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (53,215,9,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (53,217,9,60,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (54,235,10,10,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (54,236,10,39,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (54,278,11,43,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (54,245,10,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (54,243,10,78,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (54,250,10,89,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (55,318,13,3,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (55,398,16,10,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (55,396,16,31,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (55,326,13,49,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (55,412,16,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (57,435,17,2,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (57,514,20,9,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (57,513,20,77,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (58,487,19,7,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (58,487,19,64,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (59,615,24,3,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (59,539,21,7,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (59,607,24,54,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (59,526,21,62,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (60,557,22,56,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (60,583,23,62,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (61,634,25,28,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (61,634,25,50,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (61,631,25,66,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (61,713,28,84,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (61,633,25,86,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (61,646,25,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (62,671,26,5,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (62,699,27,14,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (63,743,29,42,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (65,839,33,7,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (65,839,33,20,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (65,929,36,21,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (65,839,33,32,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (65,852,33,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (66,879,34,4,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (66,876,34,56,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (66,884,34,59,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (66,884,34,71,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (66,871,34,82,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (67,947,37,19,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (67,958,37,31,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (67,1024,40,55,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (67,946,37,80,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (68,995,39,28,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (68,979,38,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (68,997,39,55,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (68,969,38,60,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (68,969,38,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (68,1002,39,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (70,1106,43,10,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (70,1086,42,68,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (70,1085,42,78,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (70,1086,42,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (71,1154,45,62,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (71,1153,45,67,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (72,1187,46,31,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (72,1219,47,73,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (72,1183,46,83,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (73,111,5,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (74,570,22,29,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (74,213,9,56,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (74,230,9,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (75,357,14,42,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (75,423,17,54,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (76,531,21,72,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (76,248,10,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (77,930,36,39,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (77,483,19,74,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (77,919,36,86,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (78,842,33,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (78,844,33,53,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (78,842,33,74,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (79,16,1,22,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (79,9,1,31,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (80,1075,42,7,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (80,1153,45,75,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (80,1153,45,86,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (81,879,34,25,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (81,876,34,51,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (81,633,25,86,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (81,632,25,89,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (81,632,25,120,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (82,332,13,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (82,329,13,82,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (83,749,29,36,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (83,740,29,66,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (83,749,29,89,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (84,1184,46,53,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (84,1047,41,68,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (84,1049,41,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (85,189,8,10,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (85,193,8,46,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (86,658,26,13,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (86,653,26,55,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (87,946,37,29,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (87,768,30,59,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (87,942,37,92,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (87,767,30,103,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (87,757,30,111,'乌龙',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (88,1129,44,14,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (89,842,33,70,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (90,242,10,50,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (90,242,10,82,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (90,243,10,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (91,919,36,79,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (91,218,9,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (91,919,36,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (92,1154,45,36,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (92,1154,45,38,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (92,16,1,42,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (92,1153,45,60,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (92,9,1,69,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (93,734,29,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (94,641,25,9,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (94,329,13,31,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (94,641,25,33,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (94,644,25,57,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (94,633,25,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (95,652,26,15,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (95,949,37,26,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (95,946,37,40,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (95,945,37,55,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (95,661,26,67,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (97,842,33,60,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (97,844,33,66,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (98,738,29,30,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (98,641,25,41,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (98,747,29,88,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (99,931,36,36,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (99,1154,45,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (99,1154,45,93,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (100,956,37,10,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (100,193,8,67,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (100,945,37,112,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (100,958,37,120,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (101,749,29,22,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (101,740,29,58,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (102,1162,45,55,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (102,960,37,85,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (102,958,37,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,1148,45,3,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,1146,45,18,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,1151,45,37,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,1151,45,45,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,842,33,48,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,844,33,54,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,842,33,66,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,1151,45,87,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,839,33,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (103,1154,45,90,'运动战',NOW());
INSERT INTO `goal` (`match_id`,`player_id`,`nation_id`,`minute`,`goal_type`,`created_at`) VALUES (104,735,29,106,'运动战',NOW());

-- 表8 standing 积分榜（小组赛 72 场自动计算）
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (1,1,3,3,0,0,6,0,6,9);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (1,2,3,1,1,1,2,3,-1,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (1,3,3,1,0,2,2,3,-1,3);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (1,4,3,0,1,2,2,6,-4,1);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (2,5,3,1,1,1,8,3,5,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (2,6,3,1,1,1,5,6,-1,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (2,7,3,0,1,2,2,10,-8,1);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (2,8,3,2,1,0,7,3,4,7);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (3,9,3,2,1,0,7,1,6,7);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (3,10,3,2,1,0,6,3,3,7);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (3,11,3,0,0,3,2,8,-6,0);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (3,12,3,1,0,2,1,4,-3,3);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (4,13,3,2,0,1,8,4,4,6);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (4,14,3,1,1,1,2,4,-2,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (4,15,3,1,1,1,2,2,0,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (4,16,3,1,0,2,3,5,-2,3);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (5,17,3,2,0,1,10,4,6,6);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (5,18,3,0,1,2,1,9,-8,1);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (5,19,3,2,0,1,4,2,2,6);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (5,20,3,1,1,1,2,2,0,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (6,21,3,2,1,0,10,4,6,7);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (6,22,3,1,2,0,7,3,4,5);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (6,23,3,1,1,1,7,7,0,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (6,24,3,0,0,3,2,12,-10,0);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (7,25,3,1,2,0,6,2,4,5);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (7,26,3,1,2,0,5,3,2,5);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (7,27,3,0,3,0,3,3,0,3);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (7,28,3,0,1,2,4,10,-6,1);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (8,29,3,2,1,0,5,0,5,7);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (8,30,3,0,3,0,2,2,0,3);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (8,31,3,0,2,1,1,5,-4,2);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (8,32,3,0,2,1,3,4,-1,2);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (9,33,3,3,0,0,10,2,8,9);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (9,34,3,1,0,2,8,6,2,3);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (9,35,3,0,0,3,1,12,-11,0);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (9,36,3,2,0,1,8,7,1,6);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (10,37,3,3,0,0,8,1,7,9);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (10,38,3,1,1,1,5,7,-2,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (10,39,3,1,1,1,6,6,0,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (10,40,3,0,0,3,3,8,-5,0);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (11,41,3,1,2,0,6,1,5,5);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (11,42,3,1,1,1,4,3,1,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (11,43,3,0,0,3,2,11,-9,0);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (11,44,3,2,1,0,4,1,3,7);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (12,45,3,2,1,0,6,2,4,7);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (12,46,3,2,0,1,5,5,0,6);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (12,47,3,1,1,1,2,2,0,4);
INSERT INTO `standing` (`group_id`,`nation_id`,`played`,`win`,`draw`,`loss`,`goals_for`,`goals_against`,`goal_diff`,`points`) VALUES (12,48,3,0,0,3,0,4,-4,0);

-- ============================================================
-- 恢复外键检查 + 外键约束
-- ============================================================
SET FOREIGN_KEY_CHECKS = 1;

ALTER TABLE `member` ADD CONSTRAINT `fk_member_team` FOREIGN KEY (`team_id`) REFERENCES `team`(`id`);
ALTER TABLE `nation` ADD CONSTRAINT `fk_nation_group` FOREIGN KEY (`group_id`) REFERENCES `match_group`(`id`);
ALTER TABLE `player` ADD CONSTRAINT `fk_player_nation` FOREIGN KEY (`nation_id`) REFERENCES `nation`(`id`);
ALTER TABLE `match` ADD CONSTRAINT `fk_match_group` FOREIGN KEY (`group_id`) REFERENCES `match_group`(`id`);
ALTER TABLE `match` ADD CONSTRAINT `fk_match_home` FOREIGN KEY (`home_nation_id`) REFERENCES `nation`(`id`);
ALTER TABLE `match` ADD CONSTRAINT `fk_match_away` FOREIGN KEY (`away_nation_id`) REFERENCES `nation`(`id`);
ALTER TABLE `standing` ADD CONSTRAINT `fk_standing_group` FOREIGN KEY (`group_id`) REFERENCES `match_group`(`id`);
ALTER TABLE `standing` ADD CONSTRAINT `fk_standing_nation` FOREIGN KEY (`nation_id`) REFERENCES `nation`(`id`);
ALTER TABLE `goal` ADD CONSTRAINT `fk_goal_match` FOREIGN KEY (`match_id`) REFERENCES `match`(`id`);
ALTER TABLE `goal` ADD CONSTRAINT `fk_goal_player` FOREIGN KEY (`player_id`) REFERENCES `player`(`id`);
ALTER TABLE `goal` ADD CONSTRAINT `fk_goal_nation` FOREIGN KEY (`nation_id`) REFERENCES `nation`(`id`);
ALTER TABLE `news` ADD CONSTRAINT `fk_news_author` FOREIGN KEY (`author_id`) REFERENCES `admin`(`id`);
ALTER TABLE `comment` ADD CONSTRAINT `fk_comment_news` FOREIGN KEY (`news_id`) REFERENCES `news`(`id`);
ALTER TABLE `player_commercial` ADD CONSTRAINT `fk_commercial_player` FOREIGN KEY (`player_id`) REFERENCES `player`(`id`);
ALTER TABLE `heat_record` ADD CONSTRAINT `fk_heat_player` FOREIGN KEY (`player_id`) REFERENCES `player`(`id`);
ALTER TABLE `heat_record` ADD CONSTRAINT `fk_heat_nation` FOREIGN KEY (`nation_id`) REFERENCES `nation`(`id`);
ALTER TABLE `betting_odds` ADD CONSTRAINT `fk_odds_match` FOREIGN KEY (`match_id`) REFERENCES `match`(`id`);
