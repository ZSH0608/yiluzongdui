# 一路纵队 · 团队主页（课程设计）

南开大学《互联网数据库开发》—— PHP + MySQL + 原生 MVC 世界杯主题站点。

## 项目结构

```text
团队主页/
├── install.sh / install.ps1   # 一键部署
├── public/                    # Web 根目录（对外唯一入口）
│   ├── index.php              # 前端控制器入口
│   └── assets/                # 静态资源（样式、脚本、国旗、球员照片）
├── app/
│   ├── config/                # config.example.php → 本机 config.php（不入库）
│   ├── core/                  # App / Controller / Model / View / Database
│   ├── controllers/           # 前后台控制器
│   ├── models/                # 数据访问
│   └── views/                 # front / admin / layouts
├── data/
│   ├── install.sql            # 14 张表 + 种子数据
│   ├── team/                  # 团队文档、PPT、Tower 截图
│   ├── personal/              # 个人作业 zip
│   └── analysis/              # 大屏统计快照
├── database/                  # 数据来源与种子构建说明
├── docs/                      # 图表等修订说明
├── tests/                     # 测试脚本
└── tools/                     # 辅助脚本（含 write_config.php）
```

### 主要模块

| 模块 | 说明 |
|------|------|
| 前台 | 首页、球队、球员、赛程/对阵、积分榜、射手榜、数据大屏、资讯、留言、作业下载 |
| 后台 | 管理员登录后维护球队/球员/赛程/积分/资讯/留言等 |
| 数据库 | `admin` `team` `member` `nation` `player` `match_group` `match` `standing` `goal` `news` `message` `comment` `resource` `player_commercial` |

## 一键部署

### 环境

- PHP ≥ 8.0，扩展：`pdo_mysql`
- MySQL 8.x，命令行可执行 `mysql`

### macOS / Linux

```bash
cd 团队主页
bash install.sh
cd public && php -S 127.0.0.1:8000
```

### Windows

```powershell
cd 团队主页
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
cd public
php -S 127.0.0.1:8000
```

脚本会：检查环境 → 生成 `app/config/config.php`（已存在则不覆盖）→ 导入 `data/install.sql` → 冒烟检查。

- 前台：http://127.0.0.1:8000/index.php  
- 后台：http://127.0.0.1:8000/index.php?c=admin&a=login  
- 默认账号：`admin` / `admin123`

生产环境请将站点根目录指向本目录下的 `public/`。详细说明见 `data/team/` 中的《部署文档》《用户手册》。

## 编码约定

- 类名大驼峰、方法/变量小驼峰；数据表与字段小写下划线  
- 每个 PHP 文件保留团队注释头  
- MVC 分层：业务走 Controller → Model → View  
