# ============================================================
# Windows 开发环境一键安装脚本
# 前提：已装 Node.js (>=18) 和 npm
# 功能：自动下载安装 Java 17 / Maven / PostgreSQL / Redis
# ============================================================
param(
    [string]$InstallPath = "C:\dev"
)

$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path $InstallPath | Out-Null
Push-Location $InstallPath

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  云途拉新系统 - Windows 开发环境一键安装" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# -------- 1. Java 17 (Eclipse Temurin) --------
function Install-Java {
    if (Get-Command java -ErrorAction SilentlyContinue) {
        Write-Host "[Java] 已安装，跳过" -ForegroundColor Green
        return
    }
    Write-Host "[Java] 安装中 (Temurin OpenJDK 17)..." -ForegroundColor Yellow
    $url = "https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse?project=jdk"
    $zip = "$InstallPath\jdk17.zip"
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath "$InstallPath\java" -Force
    Remove-Item $zip
    $jdkDir = Get-ChildItem "$InstallPath\java" | Select-Object -First 1
    [Environment]::SetEnvironmentVariable("JAVA_HOME", "$($jdkDir.FullName)", "User")
    Add-ToUserPath "$($jdkDir.FullName)\bin"
    Write-Host "[Java] 安装完成 → $($jdkDir.FullName)" -ForegroundColor Green
}

# -------- 2. Maven --------
function Install-Maven {
    if (Get-Command mvn -ErrorAction SilentlyContinue) {
        Write-Host "[Maven] 已安装，跳过" -ForegroundColor Green
        return
    }
    Write-Host "[Maven] 安装中..." -ForegroundColor Yellow
    $url = "https://dlcdn.apache.org/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip"
    $zip = "$InstallPath\maven.zip"
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $InstallPath -Force
    Remove-Item $zip
    $mavenDir = "$InstallPath\apache-maven-3.9.6"
    [Environment]::SetEnvironmentVariable("MAVEN_HOME", $mavenDir, "User")
    Add-ToUserPath "$mavenDir\bin"
    Write-Host "[Maven] 安装完成 → $mavenDir" -ForegroundColor Green
}

# -------- 3. PostgreSQL --------
function Install-PostgreSQL {
    if (Get-Command psql -ErrorAction SilentlyContinue) {
        Write-Host "[PostgreSQL] 已安装，跳过" -ForegroundColor Green
        return
    }
    Write-Host "[PostgreSQL] 安装中..." -ForegroundColor Yellow
    # 使用 Chocolatey 方式（需管理员），或提示手动安装
    try {
        choco install postgresql16 -y --params '/Password:postgres' 2>$null
    } catch {
        Write-Host "[PostgreSQL] 请手动安装: https://www.postgresql.org/download/windows/" -ForegroundColor Red
        Write-Host "  安装时设置超级用户密码为: postgres" -ForegroundColor Red
    }
}

# -------- 4. Redis (Memurai on Windows) --------
function Install-Redis {
    if (Get-Command redis-server -ErrorAction SilentlyContinue) {
        Write-Host "[Redis] 已安装，跳过" -ForegroundColor Green
        return
    }
    Write-Host "[Redis] 安装中 (Memurai 免费版)..." -ForegroundColor Yellow
    try {
        choco install memurai -y 2>$null
    } catch {
        Write-Host "[Redis] 请手动安装: https://www.memurai.com/" -ForegroundColor Red
    }
}

function Add-ToUserPath([string]$toAdd) {
    $current = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($current -notlike "*$toAdd*") {
        [Environment]::SetEnvironmentVariable("Path", "$current;$toAdd", "User")
    }
}

Install-Java
Install-Maven
Install-PostgreSQL
Install-Redis

Pop-Location

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  安装脚本执行完毕" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  重要：请 关闭并重新打开 PowerShell/CMD 窗口 以刷新 PATH" -ForegroundColor Yellow
Write-Host ""
Write-Host "然后执行：" -ForegroundColor White
Write-Host "  cd C:\Users\Administrator\Documents\Trae-CN\temp_20261215_01" -ForegroundColor Gray
Write-Host "  .\scripts\init-db.ps1              # 初始化数据库" -ForegroundColor Gray
Write-Host "  .\scripts\start-backend.ps1        # 启动后端" -ForegroundColor Gray
Write-Host "  .\scripts\start-frontend.ps1       # 启动前端" -ForegroundColor Gray
Write-Host ""
