[CmdletBinding()]
param([string]$DbHost='127.0.0.1',[int]$DbPort=3306,[Parameter(Mandatory=$true)][string]$DbName,[string]$DbUser='root',[switch]$SkipImport)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$app=Join-Path $root '团队主页'; $sql=Join-Path $app 'data\install.sql'; $config=Join-Path $app 'config\database.php'
if (!(Test-Path $sql)) { throw "找不到 $sql" }
if (!(Get-Command php -ErrorAction SilentlyContinue)) { throw '找不到 php，请先安装 PHP 并加入 PATH。' }
if (!(Get-Command mysql -ErrorAction SilentlyContinue)) { throw '找不到 mysql 客户端，请先安装 MySQL 并加入 PATH。' }
php -m | Select-String -Quiet 'pdo_mysql' | Out-Null; if (!$?) { throw 'PHP 未启用 pdo_mysql。' }
$secure=Read-Host '请输入 MySQL 密码' -AsSecureString; $bstr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure); $pass=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
try {
  & mysql --host=$DbHost --port=$DbPort --user=$DbUser "--password=$pass" -e "CREATE DATABASE IF NOT EXISTS ``$DbName`` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
  if (!$SkipImport) { Get-Content -Raw -LiteralPath $sql | & mysql --host=$DbHost --port=$DbPort --user=$DbUser "--password=$pass" $DbName }
  New-Item -ItemType Directory -Force (Split-Path $config) | Out-Null
  if (!(Test-Path $config)) {
    $q = { param($v) "'" + ([string]$v).Replace("'", "\\'") + "'" }
    $phpConfig = "<?php`r`nreturn ['host'=>$(. $q $DbHost),'port'=>$DbPort,'dbname'=>$(. $q $DbName),'user'=>$(. $q $DbUser),'password'=>$(. $q $pass),'charset'=>'utf8mb4'];`r`n"
    [IO.File]::WriteAllText($config, $phpConfig, [Text.UTF8Encoding]::new($false))
  }
  if (!(Test-Path (Join-Path $app 'public\index.php'))) { throw '找不到 public/index.php' }
  if (!(Test-Path (Join-Path $app 'public\assets\images\players'))) { throw '找不到球员图片目录' }
  Write-Host "部署检查完成。Web 根目录请指向: $(Join-Path $app 'public')" -ForegroundColor Green
} finally { $pass=$null }
