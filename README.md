# 一路纵队 · 互联网数据库开发

南开大学《互联网数据库开发》课程设计仓库。团队：一路纵队（张书晗 2413157、何熹淳 2410721、阳雨洁 2412806、张哲宇 2412101）。主题：2026 世界杯数据平台（PHP + MySQL + 原生 MVC）。

## 一、仓库结构

```text
yiluzongdui/
├── README.md                         # 本说明（结构 + 一键部署）
├── 互联网数据库开发所有作业.pdf       # 课程作业要求（如有）
└── 团队主页/                         # 课程设计项目根目录（在此执行部署）
    ├── install.sh / install.ps1      # 一键部署脚本（macOS·Linux / Windows）
    ├── public/                       # Web 根目录（对外访问入口）
    │   ├── index.php                 # 统一入口
    │   └── assets/                   # CSS / JS / 国旗 / 球员图片等静态资源
    ├── app/
    │   ├── config/                   # 配置：config.example.php（模板）→ config.php（本机，不入库）
    │   ├── core/                     # 框架核心：路由 / Controller / Model / View / Database
    │   ├── controllers/              # 控制器（前后台）
    │   ├── models/                   # 数据模型
    │   └── views/                    # 视图（front / admin / layouts）
    ├── data/
    │   ├── install.sql               # 建库建表 + 种子数据（14 张表）
    │   ├── team/                     # 团队作业：需求/设计/实现/用户/部署文档、PPT、截图
    │   ├── personal/                 # 个人作业：学号_姓名/作业N(学号_姓名).zip
    │   └── analysis/                 # 数据大屏统计快照
    ├── database/                     # 种子脚本与数据来源说明
    ├── tests/                        # 简单测试脚本
    └── tools/                        # 采集/生成辅助脚本（含 write_config.php）
```

作业下载页：`index.php?c=resource`，自动扫描 `data/team/` 与 `data/personal/`。

## 二、各目录与文件作用

| 路径 | 作用 |
|------|------|
| `团队主页/public/` | 唯一应对外暴露的 Web 根；静态资源与 `index.php` |
| `团队主页/app/` | MVC 业务代码与本机数据库配置 |
| `团队主页/data/install.sql` | 初始化数据库（导入后即可运行） |
| `团队主页/data/team/` | 团队文档与展示材料，供网站下载；部署与用户说明也在此目录 |
| `团队主页/data/personal/` | 四人个人作业压缩包 |
| `团队主页/database/` | 赛事种子构建脚本与数据来源说明 |
| `团队主页/install.sh` / `install.ps1` | 一键检查环境、生成配置、导入 SQL、冒烟自检 |

## 三、一键部署

前置：本机已安装 PHP ≥ 8.0（含 pdo_mysql）与 MySQL 8.x，且命令行能执行 `php`、`mysql`。

### macOS / Linux

```bash
cd 团队主页
bash install.sh
```

按提示输入 MySQL 主机 / 端口 / 库名 / 用户 / 密码。成功后：

```bash
cd public
php -S 127.0.0.1:8000
```

### Windows PowerShell

```powershell
cd 团队主页
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
cd public
php -S 127.0.0.1:8000
```

### 访问地址

| 页面 | URL |
|------|-----|
| 前台首页 | http://127.0.0.1:8000/index.php |
| 后台登录 | http://127.0.0.1:8000/index.php?c=admin&a=login |
| 默认管理员 | 用户名与密码均为成员学号（如 2413157 / 2413157） |

更细的参数、手动部署与生产环境说明见：

- `团队主页/data/team/一路纵队_部署文档(2413157_2410721_2412806_2412101).pdf`
- `团队主页/data/team/一路纵队_用户手册(2413157_2410721_2412806_2412101).pdf`
