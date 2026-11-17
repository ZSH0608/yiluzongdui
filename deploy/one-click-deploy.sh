#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; APP="$ROOT/团队主页"; SQL="$APP/data/install.sql"
DB_HOST=127.0.0.1; DB_PORT=3306; DB_NAME=''; DB_USER=root; SKIP=0
while [[ $# -gt 0 ]]; do case "$1" in --db-host) DB_HOST="$2"; shift 2;; --db-port) DB_PORT="$2"; shift 2;; --db-name) DB_NAME="$2"; shift 2;; --db-user) DB_USER="$2"; shift 2;; --skip-import) SKIP=1; shift;; *) echo "未知参数: $1"; exit 2;; esac; done
[[ -n "$DB_NAME" ]] || { echo '必须提供 --db-name'; exit 2; }; command -v php >/dev/null || { echo '找不到 php'; exit 1; }; command -v mysql >/dev/null || { echo '找不到 mysql'; exit 1; }; [[ -f "$SQL" ]] || { echo '找不到 install.sql'; exit 1; }
read -r -s -p '请输入 MySQL 密码: ' MYSQL_PWD; echo
export DB_HOST DB_PORT DB_NAME DB_USER DB_PASSWORD="$MYSQL_PWD"
mysql --host="$DB_HOST" --port="$DB_PORT" --user="$DB_USER" --password="$MYSQL_PWD" -e "CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
if [[ "$SKIP" == 0 ]]; then mysql --host="$DB_HOST" --port="$DB_PORT" --user="$DB_USER" --password="$MYSQL_PWD" "$DB_NAME" < "$SQL"; fi
mkdir -p "$APP/config"; if [[ ! -f "$APP/config/database.php" ]]; then printf "<?php\nreturn %s;\n" "$(php -r 'echo var_export(["host"=>getenv("DB_HOST"),"port"=>(int)getenv("DB_PORT"),"dbname"=>getenv("DB_NAME"),"user"=>getenv("DB_USER"),"password"=>getenv("DB_PASSWORD"),"charset"=>"utf8mb4"],true);' )" > "$APP/config/database.php"; fi
unset MYSQL_PWD DB_PASSWORD
[[ -f "$APP/public/index.php" && -d "$APP/public/assets/images/players" ]] || { echo '项目入口或图片目录缺失'; exit 1; }; echo "部署检查完成。Web 根目录请指向: $APP/public"
