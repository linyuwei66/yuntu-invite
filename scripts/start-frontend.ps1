# ============================================================
# 启动 Vue 前端（开发模式）
# 自动检测后端是否就绪，提示配置
# ============================================================
$ErrorActionPreference = "Continue"
$ProjectRoot = Resolve-Path "$PSScriptRoot\.."
$FrontendDir = "$ProjectRoot\frontend"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  云途拉新系统 - 前端启动" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查 Node
try {
    $nodeVer = & node --version
    Write-Host "✅ Node: $nodeVer" -ForegroundColor Green
} catch {
    Write-Host "❌ 未找到 Node.js，请先安装 Node 18+: https://nodejs.org/" -ForegroundColor Red
    exit 1
}

# 检查端口 5173
$port = Get-NetTCPConnection -LocalPort 5173 -ErrorAction SilentlyContinue
if ($port -and $port.State -eq "Listen") {
    Write-Host "⚠️  5173 端口已被占用" -ForegroundColor Yellow
    exit 0
}

Push-Location $FrontendDir

# 检查依赖是否已安装
if (-not (Test-Path "node_modules")) {
    Write-Host "📦 首次启动，安装依赖..." -ForegroundColor Yellow
    & npm install --no-audit --no-fund 2>&1 | Select-Object -Last 3
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 依赖安装失败" -ForegroundColor Red
        Pop-Location
        exit 1
    }
    Write-Host "✅ 依赖安装完成" -ForegroundColor Green
}

Write-Host "🚀 启动 Vite 开发服务器..." -ForegroundColor Yellow
Write-Host ""
Write-Host "  广告落地页:   http://localhost:5173/" -ForegroundColor White
Write-Host "  邀请链接示例: http://localhost:5173/r/$(($ProjectRoot | Split-Path -Leaf).Substring(0,6).ToUpper())" -ForegroundColor Gray
Write-Host "  邀请人中心:   http://localhost:5173/inviter" -ForegroundColor White
Write-Host "  管理后台:     http://localhost:5173/admin" -ForegroundColor White
Write-Host ""
Write-Host "  后端 API 地址: http://localhost:8080/api (Vite 代理已配置)" -ForegroundColor Gray
Write-Host "  管理端默认账号: admin / admin123" -ForegroundColor Gray
Write-Host ""

try {
    & npm run dev
} finally {
    Pop-Location
}
