#!/usr/bin/env bash
# ============================================================
# 文件名 : install.sh
# 功能   : 一路纵队团队主页 一键部署（检查环境、写配置、导入库、冒烟检查）
# 团队   : 一路纵队
# 用法   :
#   cd 团队主页
#   bash install.sh
#   bash install.sh --db-user root --db-name yilu_team
#   bash install.sh --skip-import          # 仅写/检查配置，不导入 SQL
#   bash install.sh --yes                  # 非交互：缺省参数直接用默认值
# ============================================================

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-yilu_team}"
DB_USER="${DB_USER:-root}"
DB_PASS="${DB_PASS-}"
SKIP_IMPORT=0
ASSUME_YES=0
FRESH=0

usage() {
  cat <<'EOF'
用法: bash install.sh [选项]

选项:
  --db-host HOST       MySQL 主机（默认 127.0.0.1）
  --db-port PORT       MySQL 端口（默认 3306）
  --db-name NAME       数据库名（默认 yilu_team）
  --db-user USER       数据库用户（默认 root）
  --db-pass PASS       数据库密码（也可用环境变量 DB_PASS）
  --skip-import        跳过导入 data/install.sql
  --fresh              删除并重建数据库后再导入（会清空原有数据）
  --yes, -y            非交互，未提供的参数使用默认值
  -h, --help           显示帮助
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --db-host) DB_HOST="$2"; shift 2 ;;
    --db-port) DB_PORT="$2"; shift 2 ;;
    --db-name) DB_NAME="$2"; shift 2 ;;
    --db-user) DB_USER="$2"; shift 2 ;;
    --db-pass) DB_PASS="$2"; shift 2 ;;
    --skip-import) SKIP_IMPORT=1; shift ;;
    --fresh) FRESH=1; shift ;;
    --yes|-y) ASSUME_YES=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "未知参数: $1"; usage; exit 1 ;;
  esac
done

prompt() {
  # $1=变量名 $2=提示 $3=默认值 $4=是否隐藏输入(0/1)
  local __var="$1" __msg="$2" __def="$3" __secret="${4:-0}" __input=""
  if [[ "$ASSUME_YES" -eq 1 ]]; then
    printf -v "$__var" '%s' "${!__var:-$__def}"
    return
  fi
  if [[ "$__secret" -eq 1 ]]; then
    read -r -s -p "$__msg [$__def]: " __input
    echo
  else
    read -r -p "$__msg [$__def]: " __input
  fi
  if [[ -z "$__input" ]]; then
    printf -v "$__var" '%s' "$__def"
  else
    printf -v "$__var" '%s' "$__input"
  fi
}

echo "==> [1/5] 检查运行环境"
command -v php >/dev/null || { echo "错误: 未找到 php，请先安装 PHP 8+"; exit 1; }
command -v mysql >/dev/null || { echo "错误: 未找到 mysql 客户端，请先安装 MySQL 并保证 mysql 在 PATH 中"; exit 1; }
php -r 'exit(extension_loaded("pdo_mysql")?0:1);' || { echo "错误: PHP 未启用 pdo_mysql 扩展"; exit 1; }
[[ -f "data/install.sql" ]] || { echo "错误: 找不到 data/install.sql，请在「团队主页」目录执行本脚本"; exit 1; }
[[ -f "app/config/config.example.php" ]] || { echo "错误: 找不到 app/config/config.example.php"; exit 1; }
[[ -f "public/index.php" ]] || { echo "错误: 找不到 public/index.php"; exit 1; }
echo "    PHP $(php -r 'echo PHP_VERSION;') / mysql 客户端就绪"

echo "==> [2/5] 采集数据库连接参数"
prompt DB_HOST "MySQL 主机" "$DB_HOST"
prompt DB_PORT "MySQL 端口" "$DB_PORT"
prompt DB_NAME "数据库名" "$DB_NAME"
prompt DB_USER "数据库用户" "$DB_USER"
if [[ -z "${DB_PASS}" && "$ASSUME_YES" -eq 0 ]]; then
  read -r -s -p "MySQL 密码（可留空）: " DB_PASS
  echo
elif [[ -z "${DB_PASS}" ]]; then
  DB_PASS=""
fi

mysql_cli() {
  if [[ -n "$DB_PASS" ]]; then
    mysql --protocol=TCP -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$@"
  else
    mysql --protocol=TCP -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" "$@"
  fi
}

echo "==> [3/5] 写入本地配置 app/config/config.php"
CONFIG_FILE="app/config/config.php"
WRITE_RESULT="$(php tools/write_config.php "$DB_HOST" "$DB_PORT" "$DB_USER" "$DB_PASS" "$DB_NAME")"
if [[ "$WRITE_RESULT" == "EXISTS" ]]; then
  echo "    已存在 $CONFIG_FILE，不覆盖（如需重写请先手动删除该文件）"
else
  echo "    已从模板生成 $CONFIG_FILE"
fi

echo "==> [4/5] 导入数据库"
echo "    连接测试…"
mysql_cli -e "SELECT 1;" >/dev/null

if [[ "$SKIP_IMPORT" -eq 1 ]]; then
  echo "    已跳过导入（--skip-import）"
else
  EXISTING_TABLES="$(mysql_cli -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${DB_NAME}';" 2>/dev/null || echo 0)"
  if [[ "$FRESH" -eq 1 ]]; then
    echo "    --fresh：删除并重建数据库 ${DB_NAME}"
    mysql_cli -e "DROP DATABASE IF EXISTS \`${DB_NAME}\`;"
    EXISTING_TABLES=0
  fi
  if [[ "${EXISTING_TABLES}" =~ ^[0-9]+$ ]] && [[ "$EXISTING_TABLES" -ge 10 ]]; then
    echo "    检测到数据库 ${DB_NAME} 已有 ${EXISTING_TABLES} 张表，跳过导入以保护现有数据"
    echo "    如需清空重装，请执行: bash install.sh --fresh"
  else
    echo "    导入 data/install.sql（首次较慢，请稍候）…"
    mysql_cli < data/install.sql
    echo "    导入完成"
  fi
fi

echo "==> [5/5] 冒烟检查"
php -r '
  define("APP_ROOT", getcwd());
  require APP_ROOT . "/app/config/database.php";
  $pdo = Database::getConnection();
  $n = (int)$pdo->query("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE()")->fetchColumn();
  if ($n < 10) { fwrite(STDERR, "表数量异常: {$n}\n"); exit(1); }
  $admin = $pdo->query("SELECT username FROM admin LIMIT 1")->fetchColumn();
  echo "    数据库连接成功，当前库共 {$n} 张表，管理员账号示例: {$admin}\n";
'
[[ -d "public/assets/images/players" ]] || echo "    警告: 缺少 public/assets/images/players 目录"
[[ -f "public/index.php" ]] && echo "    入口文件 public/index.php 存在"

cat <<EOF

============================================================
部署成功
------------------------------------------------------------
启动（PHP 内置服务器，开发环境推荐）:
  cd "$ROOT_DIR/public"
  php -S 127.0.0.1:8000

访问:
  前台  http://127.0.0.1:8000/index.php
  后台  http://127.0.0.1:8000/index.php?c=admin&a=login
  默认管理员  用户名与密码均为成员学号（如 2413157 / 2413157）

生产环境请将 Web 根目录指向:
  $ROOT_DIR/public
============================================================
EOF
