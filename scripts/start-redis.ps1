# ============================================================
# 启动 Redis (Windows)
# 优先查找 Memurai，如果是 Docker Desktop 就用 docker
# ============================================================
Write-Host "[Redis] 启动检查..." -ForegroundColor Yellow

# 方式1: 检查 6379 端口是否已在监听
$listening = Get-NetTCPConnection -LocalPort 6379 -ErrorAction SilentlyContinue
if ($listening -and $listening.State -eq "Listen") {
    Write-Host "✅ Redis 已在运行 (port 6379)" -ForegroundColor Green
    exit 0
}

# 方式2: Memurai
try {
    $memurai = Get-Command memurai -ErrorAction SilentlyContinue
    if ($memurai) {
        Start-Process -FilePath "memurai" -WindowStyle Hidden
        Start-Sleep 2
        Write-Host "✅ Memurai (Redis) 已启动" -ForegroundColor Green
        exit 0
    }
} catch {}

# 方式3: Docker
try {
    $docker = Get-Command docker -ErrorAction SilentlyContinue
    if ($docker) {
        $container = & docker ps --filter "name=yuntu-redis" --format "{{.ID}}" 2>$null
        if (-not $container) {
            & docker run -d --name yuntu-redis -p 6379:6379 redis:7-alpine 2>&1 | Out-Null
            Write-Host "✅ Docker Redis 已启动" -ForegroundColor Green
        } else {
            Write-Host "✅ Docker Redis 已存在" -ForegroundColor Green
        }
        exit 0
    }
} catch {}

Write-Host "❌ 未找到可用的 Redis 实现，请先安装以下之一：" -ForegroundColor Red
Write-Host "   1. Memurai (Windows原生): https://www.memurai.com/" -ForegroundColor Gray
Write-Host "   2. Docker Desktop (推荐): 然后执行 docker run -d --name yuntu-redis -p 6379:6379 redis:7-alpine" -ForegroundColor Gray
Write-Host ""
exit 1
