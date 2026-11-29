# ============================================================
# 文件名 : install.ps1
# 功能   : 一路纵队团队主页 Windows 一键部署
# 团队   : 一路纵队
# 用法   :
#   cd 团队主页
#   Set-ExecutionPolicy -Scope Process Bypass
#   .\install.ps1
#   .\install.ps1 -DbUser root -DbName yilu_team -DbPass "你的密码"
#   .\install.ps1 -SkipImport
# ============================================================

[CmdletBinding()]
param(
    [string]$DbHost = "127.0.0.1",
    [int]$DbPort = 3306,
    [string]$DbName = "yilu_team",
    [string]$DbUser = "root",
    [string]$DbPass = "",
    [switch]$SkipImport,
    [switch]$Fresh,
    [switch]$Yes
)

$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RootDir

function Read-Value([string]$Prompt, [string]$Default, [switch]$Secret) {
    if ($Yes) { return $Default }
    if ($Secret) {
        $secure = Read-Host "$Prompt [$Default]" -AsSecureString
        $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
        try {
            $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
        } finally {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
        }
        if ([string]::IsNullOrEmpty($plain)) { return $Default }
        return $plain
    }
    $val = Read-Host "$Prompt [$Default]"
    if ([string]::IsNullOrWhiteSpace($val)) { return $Default }
    return $val
}

Write-Host "==> [1/5] 检查运行环境"
if (-not (Get-Command php -ErrorAction SilentlyContinue)) { throw "未找到 php，请先安装 PHP 8+ 并加入 PATH" }
if (-not (Get-Command mysql -ErrorAction SilentlyContinue)) { throw "未找到 mysql 客户端，请先安装 MySQL 并加入 PATH" }
& php -r 'exit(extension_loaded("pdo_mysql")?0:1);'
if ($LASTEXITCODE -ne 0) { throw "PHP 未启用 pdo_mysql 扩展" }
if (-not (Test-Path "data/install.sql")) { throw "找不到 data/install.sql，请在「团队主页」目录执行本脚本" }
if (-not (Test-Path "app/config/config.example.php")) { throw "找不到 app/config/config.example.php" }
if (-not (Test-Path "public/index.php")) { throw "找不到 public/index.php" }
if (-not (Test-Path "tools/write_config.php")) { throw "找不到 tools/write_config.php" }
Write-Host "    环境检查通过"

Write-Host "==> [2/5] 采集数据库连接参数"
$DbHost = Read-Value "MySQL 主机" $DbHost
$DbPort = [int](Read-Value "MySQL 端口" "$DbPort")
$DbName = Read-Value "数据库名" $DbName
$DbUser = Read-Value "数据库用户" $DbUser
if ([string]::IsNullOrEmpty($DbPass) -and -not $Yes) {
    $DbPass = Read-Value "MySQL 密码（可留空）" "" -Secret
}

Write-Host "==> [3/5] 写入本地配置 app/config/config.php"
$writeOut = & php tools/write_config.php $DbHost $DbPort $DbUser $DbPass $DbName
if ($LASTEXITCODE -ne 0) { throw "写入配置失败" }
if ($writeOut -match "EXISTS") {
    Write-Host "    已存在 app/config/config.php，不覆盖（如需重写请先手动删除该文件）"
} else {
    Write-Host "    已从模板生成 app/config/config.php"
}

Write-Host "==> [4/5] 导入数据库"
$mysqlArgs = @("--protocol=TCP", "-h$DbHost", "-P$DbPort", "-u$DbUser")
if (-not [string]::IsNullOrEmpty($DbPass)) {
    $mysqlArgs += "-p$DbPass"
}

Write-Host "    连接测试…"
& mysql @mysqlArgs -e "SELECT 1;" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "无法连接 MySQL，请检查主机/端口/账号密码" }

if ($SkipImport) {
    Write-Host "    已跳过导入（-SkipImport）"
} else {
    $existing = 0
    $countOut = & mysql @mysqlArgs -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DbName';" 2>$null
    if ($LASTEXITCODE -eq 0 -and $countOut) { $existing = [int]$countOut }

    if ($Fresh) {
        Write-Host "    -Fresh：删除并重建数据库 $DbName"
        & mysql @mysqlArgs -e "DROP DATABASE IF EXISTS ``$DbName``;"
        if ($LASTEXITCODE -ne 0) { throw "删除数据库失败" }
        $existing = 0
    }

    if ($existing -ge 10) {
        Write-Host "    检测到数据库 $DbName 已有 $existing 张表，跳过导入以保护现有数据"
        Write-Host "    如需清空重装，请执行: .\install.ps1 -Fresh"
    } else {
        Write-Host "    导入 data/install.sql（首次较慢，请稍候）…"
        $passPart = if ([string]::IsNullOrEmpty($DbPass)) { "" } else { " -p$DbPass" }
        cmd /c "mysql --protocol=TCP -h$DbHost -P$DbPort -u$DbUser$passPart < data\install.sql"
        if ($LASTEXITCODE -ne 0) { throw "导入 SQL 失败" }
        Write-Host "    导入完成"
    }
}

Write-Host "==> [5/5] 冒烟检查"
& php -r "define('APP_ROOT', getcwd()); require APP_ROOT . '/app/config/database.php'; `$pdo = Database::getConnection(); `$n = (int)`$pdo->query('SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE()')->fetchColumn(); if (`$n < 10) { fwrite(STDERR, \"表数量异常: `$n`n\"); exit(1); } `$admin = `$pdo->query('SELECT username FROM admin LIMIT 1')->fetchColumn(); echo \"    数据库连接成功，当前库共 `$n 张表，管理员账号示例: `$admin`n\";"
if ($LASTEXITCODE -ne 0) { throw "冒烟检查失败" }

Write-Host ""
Write-Host "============================================================"
Write-Host "部署成功"
Write-Host "------------------------------------------------------------"
Write-Host "启动（PHP 内置服务器）:"
Write-Host "  cd `"$RootDir\public`""
Write-Host "  php -S 127.0.0.1:8000"
Write-Host ""
Write-Host "访问:"
Write-Host "  前台  http://127.0.0.1:8000/index.php"
Write-Host "  后台  http://127.0.0.1:8000/index.php?c=admin&a=login"
Write-Host "  默认管理员  用户名与密码均为成员学号（如 2413157 / 2413157）"
Write-Host ""
Write-Host "生产环境请将 Web 根目录指向:"
Write-Host "  $RootDir\public"
Write-Host "============================================================"
