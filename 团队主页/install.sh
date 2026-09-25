#!/bin/bash
# ============================================================
# 文件名 : install.sh
# 功能   : 一路纵队团队主页 一键部署脚本（加分项）
# 团队   : 一路纵队
# 日期   : 2026-09-25
# 版本   : v1.0
# 用法   : bash install.sh
# ============================================================

set -e

DB_USER="root"
DB_PASS="你的MySQL密码"
DB_NAME="yilu_team"
DB_HOST="127.0.0.1"

echo "==> [1/3] 创建数据库 ${DB_NAME}"
mysql -u"${DB_USER}" -p"${DB_PASS}" -h"${DB_HOST}" \
  -e "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

echo "==> [2/3] 导入表结构与初始数据"
mysql -u"${DB_USER}" -p"${DB_PASS}" -h"${DB_HOST}" "${DB_NAME}" < data/install.sql

echo "==> [3/3] 部署完成"
echo ""
echo "启动服务："
echo "  cd public && php -S 127.0.0.1:8000"
echo "访问地址："
echo "  前台 http://127.0.0.1:8000/index.php"
echo "  后台 http://127.0.0.1:8000/index.php?c=admin&a=login"
