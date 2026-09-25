# 一路纵队 · 团队主页（课程设计）

> 南开大学《互联网数据库开发》课程设计 —— PHP + MySQL + MVC 团队项目

## 一、项目简介

本仓库为「一路纵队」团队的课程设计项目，主题为**世界杯**。项目包含：

- **前台**：团队及个人展示、留言板、世界杯赛事数据可视化等
- **后台**：团队/个人信息编辑、资讯发布、赛事数据管理等
- **数据库**：> 10 张数据表（`data/install.sql`）
- **动态图形**：使用 ECharts / Chart.js 展示数据

## 二、目录结构

```
团队主页/
├── public/                 # Web 根目录（对外访问入口）
│   ├── index.php           # 统一入口（前端控制器）
│   └── assets/             # 静态资源 css/js/img/uploads
├── app/                    # 应用代码
│   ├── config/             # 配置（数据库连接等）
│   ├── core/               # 框架核心（App/Controller/Model/View）
│   ├── controllers/        # 控制器层（C）
│   ├── models/             # 模型层（M）
│   └── views/              # 视图层（V）
│       ├── front/          # 前台视图
│       ├── admin/          # 后台视图
│       └── layouts/        # 公共布局
├── data/                   # 作业要求目录
│   ├── install.sql         # 数据库初始化脚本
│   ├── team/               # 团队作业文件（下载链接指向这里）
│   └── personal/           # 个人作业文件（下载链接指向这里）
└── database/               # 数据库相关说明
```

## 三、运行环境

| 组件 | 版本 |
|------|------|
| PHP | ≥ 8.0 |
| MySQL | 8.x |
| Web 服务器 | Apache / Nginx / PHP 内置服务器 |

## 四、本地启动

```bash
# 进入 public 目录，用 PHP 内置服务器启动
cd 团队主页/public
php -S 127.0.0.1:8000

# 浏览器访问
# 首页:    http://127.0.0.1:8000/index.php
# 指定路由: http://127.0.0.1:8000/index.php?c=home&a=index
```

首次使用需先导入数据库：

```bash
mysql -u root -p < data/install.sql
```

## 五、编码规范（作业硬性要求）

1. **统一命名规范**
   - 类名：大驼峰 `HomeController`
   - 方法名：小驼峰 `getUserList`
   - 变量：小驼峰 `$userName`
   - 数据库表：小写下划线 `team_member`
   - 数据库字段：小写下划线 `user_id`
2. **每个 PHP 文件加注释头**（文件顶部统一块注释：文件名/功能/团队/日期/版本）
3. **MVC 分层**：每个组员至少编写 Model / View / Controller 三层各一个文件

## 六、团队协作

- 代码版本控制：Git（本仓库）
- 项目管理：Trello / Tower
- 分工记录：见《实现文档》
