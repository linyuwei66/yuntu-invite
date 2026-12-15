# ============================================================
# 启动 Spring Boot 后端（开发模式）
# ============================================================
param(
    [string]$Profile = "dev"
)

$ErrorActionPreference = "Continue"
$ProjectRoot = Resolve-Path "$PSScriptRoot\.."
$BackendDir = "$ProjectRoot\backend"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  云途拉新系统 - 后端启动" -ForegroundColor Cyan
Write-Host "  Profile: $Profile" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查 Java
try {
    $javaVer = & java -version 2>&1 | Select-Object -First 1
    Write-Host "✅ Java: $javaVer" -ForegroundColor Green
} catch {
    Write-Host "❌ 未找到 Java，请先执行 scripts\install-dev-env.ps1" -ForegroundColor Red
    exit 1
}

# 检查 Maven
try {
    $mvnVer = & mvn --version 2>&1 | Select-Object -First 1
    Write-Host "✅ Maven: $mvnVer" -ForegroundColor Green
} catch {
    Write-Host "❌ 未找到 Maven，请先执行 scripts\install-dev-env.ps1" -ForegroundColor Red
    exit 1
}

# 检查 Redis
$redisCheck = & $PSScriptRoot\start-redis.ps1 2>&1
Write-Host $redisCheck

# 检查端口 8080
$port = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
if ($port -and $port.State -eq "Listen") {
    Write-Host "⚠️  8080 端口已被占用，后端可能已在运行" -ForegroundColor Yellow
    Write-Host "   如需重启，请先手动关闭占用进程" -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "📦 编译并启动后端..." -ForegroundColor Yellow
Write-Host "   地址: http://localhost:8080/api" -ForegroundColor Gray
Write-Host "   管理后台: http://localhost:5173/admin  (需先启动前端)" -ForegroundColor Gray
Write-Host ""

Push-Location $BackendDir
try {
    & mvn spring-boot:run "-Dspring-boot.run.profiles=$Profile"
} finally {
    Pop-Location
}
