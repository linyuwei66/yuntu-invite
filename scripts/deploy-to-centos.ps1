# ============================================================
# Windows 本地：一键打包 + SCP 上传 + 远程部署
# 用法: powershell -ExecutionPolicy Bypass -File .\scripts\deploy-to-centos.ps1
# 前提: 已装 scp (OpenSSH Client)，Windows 10+ 默认有
# ============================================================
param(
    [Parameter(Mandatory=$true)]
    [string]$Server,           # CentOS 服务器 IP，如 1.2.3.4

    [string]$User = "root",    # SSH 用户

    [int]$SshPort = 22,

    [string]$RemotePath = "/tmp/yuntu-deploy"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Resolve-Path "$PSScriptRoot\.."

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  云途拉新系统 → CentOS 一键部署" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  目标服务器: ${User}@${Server}:${SshPort}" -ForegroundColor Gray
Write-Host ""

# ========================================================
# Step 1: 本地打包
# ========================================================
Write-Host "[1/3] 本地 Maven 构建后端..." -ForegroundColor Yellow
Push-Location "$ProjectRoot\backend"
try {
    & mvn clean package -DskipTests -q
    if ($LASTEXITCODE -ne 0) { Write-Host "Maven 构建失败"; exit 1 }
    $Jar = Get-ChildItem target\yuntu-invite*.jar | Select-Object -First 1 -ExpandProperty FullName
    Write-Host "  ✅ JAR: $Jar" -ForegroundColor Green
} finally { Pop-Location }

Write-Host "[2/3] 本地 Vite 构建前端..." -ForegroundColor Yellow
Push-Location "$ProjectRoot\frontend"
try {
    if (-not (Test-Path "node_modules")) { & npm install --no-audit --no-fund 2>&1 | Out-Null }
    & npm run build 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host "Vite 构建失败"; exit 1 }
    Write-Host "  ✅ 前端 dist 构建完成" -ForegroundColor Green
} finally { Pop-Location }

# 组装临时目录
$Stage = "$ProjectRoot\deploy\_windows-stage"
Remove-Item -Recurse -Force $Stage -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path "$Stage\backend","$Stage\frontend","$Stage\scripts" | Out-Null

Copy-Item $Jar "$Stage\backend\"
Copy-Item "$ProjectRoot\backend\src\main\resources\application-prod.yml" "$Stage\backend\"
Copy-Item "$ProjectRoot\backend\src\main\resources\sql\init.sql" "$Stage\backend\"
Copy-Item "$ProjectRoot\frontend\dist\*" "$Stage\frontend\" -Recurse
Copy-Item "$ProjectRoot\deploy\centos\03-deploy-all.sh" "$Stage\scripts\deploy.sh"
Copy-Item "$ProjectRoot\deploy\systemd\yuntu-invite.service" "$Stage\scripts\"
Copy-Item "$ProjectRoot\deploy\nginx.conf" "$Stage\scripts\"

# 打包 tar.gz (Windows 用 tar -czf，PowerShell 自带)
$TarFile = "$ProjectRoot\deploy\yuntu-deploy.tar.gz"
Remove-Item $TarFile -Force -ErrorAction SilentlyContinue
Push-Location $Stage
try {
    tar -czf $TarFile backend frontend scripts
} finally { Pop-Location }
Remove-Item -Recurse -Force $Stage

Write-Host "  ✅ 打包完成: $TarFile" -ForegroundColor Green

# ========================================================
# Step 2: SCP 上传
# ========================================================
Write-Host "[3/3] 上传到服务器..." -ForegroundColor Yellow

& scp -P $SshPort -o StrictHostKeyChecking=no $TarFile "${User}@${Server}:$RemotePath.tar.gz"
if ($LASTEXITCODE -ne 0) {
    Write-Host "SCP 上传失败。检查:" -ForegroundColor Red
    Write-Host "  1. 服务器 IP 是否正确" -ForegroundColor Gray
    Write-Host "  2. OpenSSH Client 是否已启用: 设置 → 应用 → 可选功能 → 添加功能 → OpenSSH Client" -ForegroundColor Gray
    Write-Host "  3. 服务器 sshd 是否在 $SshPort 监听" -ForegroundColor Gray
    exit 1
}
Write-Host "  ✅ 上传完成" -ForegroundColor Green

# ========================================================
# Step 3: 远程部署
# ========================================================
Write-Host "远程解压 + 执行部署脚本..." -ForegroundColor Yellow
$RemoteCmd = @"
set -e
mkdir -p /opt/yuntu-invite
cd /opt/yuntu-invite
rm -rf backend frontend scripts
tar xzf $RemotePath.tar.gz
chmod +x scripts/deploy.sh
# 修复 Windows CRLF → Unix LF (经验教训 #1)
sed -i 's/\r$//' scripts/deploy.sh scripts/yuntu-invite.service
bash scripts/deploy.sh
"@

& ssh -p $SshPort -o StrictHostKeyChecking=no "${User}@${Server}" $RemoteCmd

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  🎉 部署流程完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  如果脚本最后显示 ✅ 部署完成：" -ForegroundColor White
Write-Host "  浏览器打开 http://$Server/  即可看到云途首页" -ForegroundColor Cyan
Write-Host "  管理后台: http://$Server/admin  (admin / admin123)" -ForegroundColor Cyan
Write-Host ""
Write-Host "  如果后端启动失败（journalctl 有错误）：" -ForegroundColor Yellow
Write-Host "  1. PostgreSQL 是否已初始化? → ssh $Server 'bash /opt/yuntu-invite/init.sql'" -ForegroundColor Gray
Write-Host "  2. Redis 是否启动? → ssh $Server 'systemctl status redis'" -ForegroundColor Gray
Write-Host "  3. 完整日志: ssh $Server 'journalctl -u yuntu-invite -n 100 --no-pager'" -ForegroundColor Gray
Write-Host ""
