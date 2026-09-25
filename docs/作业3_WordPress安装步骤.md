# 作业3 · WordPress 安装步骤记录

> 作业要求：自行安装 WordPress，随意安装模块、设计布局，记录安装步骤及最终页面。
> 本文即"安装步骤记录"，可直接作为作业文档主体。本机已实际完成安装（见文末访问信息）。

---

## 一、安装环境

| 组件 | 版本 | 说明 |
|------|------|------|
| 操作系统 | macOS (Darwin 24.6) | arm64 |
| PHP | 8.5.11（Homebrew） | 含 pdo_mysql / mysqli / gd / mbstring 等扩展 |
| MySQL | 8.4.0 | 本机 `127.0.0.1:3306`，root / `你的MySQL密码` |
| WordPress | 7.1.2 | 中文版 |
| WP-CLI | 2.12.0 | 命令行安装工具 |

---

## 二、安装步骤（逐步记录）

### 步骤 1：准备 PHP 与 MySQL

```bash
# 安装 PHP（若未装）
brew install php

# 确认 MySQL 已运行并可连接
mysql -u root -p你的MySQL密码 -e "SELECT VERSION();"
```

### 步骤 2：创建数据库

```sql
CREATE DATABASE IF NOT EXISTS `wordpress`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

命令行方式：

```bash
mysql -u root -p你的MySQL密码 -e "CREATE DATABASE IF NOT EXISTS wordpress DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```

### 步骤 3：下载 WordPress 核心文件

```bash
# 下载官方最新版压缩包
curl -fsSL https://wordpress.org/latest.tar.gz -o /tmp/wp-latest.tar.gz

# 解压到目标目录（去掉顶层 wordpress 目录）
mkdir -p 个人作业3-WordPress
tar -xzf /tmp/wp-latest.tar.gz --strip-components=1 -C 个人作业3-WordPress
```

> 备注：曾尝试 `wp core download`，因 WP-CLI 解压时 PHP 内存限制（128MB）报错，改用 curl+tar 直接下载解压，更稳定。

### 步骤 4：生成 wp-config.php 配置文件

方式 A（WP-CLI，会自动生成随机密钥）：

```bash
php -d memory_limit=512M $(which wp) config create \
  --dbname=wordpress \
  --dbuser=root \
  --dbpass=你的MySQL密码 \
  --dbhost=127.0.0.1 \
  --path=个人作业3-WordPress
```

方式 B（手动）：复制 `wp-config-sample.php` 为 `wp-config.php`，填写以下四项：

```php
define('DB_NAME', 'wordpress');
define('DB_USER', 'root');
define('DB_PASSWORD', '你的MySQL密码');
define('DB_HOST', '127.0.0.1');
```

### 步骤 5：执行安装

命令行方式：

```bash
php -d memory_limit=512M $(which wp) core install \
  --url=http://127.0.0.1:8080 \
  --title="一路纵队·羽毛球之家" \
  --admin_user=admin \
  --admin_password=你的后台密码 \
  --admin_email=team@yilu.dev \
  --path=个人作业3-WordPress
```

（等价于在浏览器打开 `http://127.0.0.1:8080/wp-admin/install.php` 走图形化安装向导。）

### 步骤 6：安装中文语言包并切换

```bash
php -d memory_limit=512M $(which wp) language core install zh_CN --path=个人作业3-WordPress
php -d memory_limit=512M $(which wp) site switch-language zh_CN --path=个人作业3-WordPress
```

### 步骤 7：设置固定链接（美化 URL）

```bash
php -d memory_limit=512M $(which wp) option update permalink_structure '/%postname%/' --path=个人作业3-WordPress
```

### 步骤 8：启动网站

```bash
cd 个人作业3-WordPress
php -S 127.0.0.1:8080
```

浏览器访问：

- 前台首页：`http://127.0.0.1:8080`
- 后台登录：`http://127.0.0.1:8080/wp-admin`（账号 `admin` / 密码 `你的后台密码`）

---

## 三、验证结果（已实测）

| 检查项 | 结果 |
|--------|------|
| 首页 HTTP 状态码 | `200` |
| 首页标题 | `一路纵队·羽毛球之家` |
| 后台登录页 | `200`，正常可登录 |
| 后台语言 | 简体中文（zh_CN 已激活） |

---

## 四、后续：安装模块（主题/插件）与设计布局

作业要求"随意安装模块、设计布局"，操作入口都在后台：

1. **安装主题**：后台 → 外观 → 主题 → 添加新主题 → 搜索（如 `FSE Sports Arena`、`High Performance`）→ 安装 → 启用
2. **安装插件**：后台 → 插件 → 安装插件 → 搜索（如 `Elementor`）→ 安装 → 启用
3. **设计布局**：用 Elementor 拖拽式编辑器改首页，或 外观 → 自定义 调整站点标题、配色、菜单
4. **发内容**：文章 → 写文章（发布羽毛球资讯）；页面 → 新建页面（做"关于我们""赛程"等栏目）

> 命令行安装主题/插件（备选）：
> `php -d memory_limit=512M $(which wp) theme install fse-sports-arena --activate --path=个人作业3-WordPress`
> `php -d memory_limit=512M $(which wp) plugin install elementor --activate --path=个人作业3-WordPress`

---

## 五、提交文档结构建议

```
作业3（学号_姓名）
├── 文档.docx
│   ├── 一、安装环境
│   ├── 二、安装步骤（含截图）
│   ├── 三、安装的模块/主题/插件（截图）
│   └── 四、最终页面效果（截图）
└── 页面截图/
    ├── 首页.png
    ├── 后台.png
    └── ...
```

> 提示：作业要求"记录安装步骤**及最终页面**"，务必附上最终前台首页 + 后台界面的截图。
