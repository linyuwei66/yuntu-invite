# ============================================================
# PostgreSQL 数据库初始化
# Windows 开发环境专用
# ============================================================
param(
    [string]$DbHost = "localhost",
    [int]$DbPort = 5432,
    [string]$DbUser = "postgres",
    [string]$DbPassword = "postgres",
    [string]$DbName = "yuntu",
    [string]$ProjectRoot = (Resolve-Path "$PSScriptRoot\..")
)

$ErrorActionPreference = "Stop"

Write-Host "[1/3] 检查 PostgreSQL 连接..." -ForegroundColor Yellow
try {
    $env:PGPASSWORD = $DbPassword
    $check = & psql -h $DbHost -p $DbPort -U $DbUser -c "SELECT 1" 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 连接失败，请确认 PostgreSQL 已启动且账号密码正确" -ForegroundColor Red
        Write-Host "   当前配置: host=$DbHost port=$DbPort user=$DbUser" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ PostgreSQL 连接成功" -ForegroundColor Green
} catch {
    Write-Host "❌ 未找到 psql 命令。请确认 PostgreSQL 已安装且已加入 PATH" -ForegroundColor Red
    exit 1
}

Write-Host "[2/3] 创建数据库 $DbName ..." -ForegroundColor Yellow
$exists = & psql -h $DbHost -p $DbPort -U $DbUser -tAc "SELECT 1 FROM pg_database WHERE datname='$DbName'" 2>&1
if ($exists -eq "1") {
    Write-Host "✅ 数据库已存在，跳过创建" -ForegroundColor Green
} else {
    & psql -h $DbHost -p $DbPort -U $DbUser -c "CREATE DATABASE $DbName WITH ENCODING 'UTF8'" 2>&1 | Out-Null
    Write-Host "✅ 数据库 $DbName 创建成功" -ForegroundColor Green
}

Write-Host "[3/3] 执行初始化 SQL ..." -ForegroundColor Yellow
$sqlFile = "$ProjectRoot\backend\src\main\resources\sql\init.sql"
if (-not (Test-Path $sqlFile)) {
    Write-Host "❌ SQL 文件不存在: $sqlFile" -ForegroundColor Red
    exit 1
}
& psql -h $DbHost -p $DbPort -U $DbUser -d $DbName -f $sqlFile 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ SQL 执行失败" -ForegroundColor Red
    exit 1
}
Write-Host "✅ 数据库表和初始数据导入成功" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  数据库初始化完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  连接信息: postgresql://$DbUser`:$DbPassword@$DbHost`:$DbPort/$DbName" -ForegroundColor White
Write-Host "  管理端默认账号: admin / admin123" -ForegroundColor White
Write-Host ""
