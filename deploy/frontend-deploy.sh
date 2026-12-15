# ============================================================
# 前端生产构建 + 部署 (Linux)
# ============================================================
#!/bin/bash
set -e

FRONTEND_DIR=$(cd "$(dirname "$0")/frontend" && pwd)
NGINX_ROOT=/var/www/yuntu-invite

echo "====== 云途拉新系统前端构建部署 ======"

# 1. 安装依赖 + 构建
echo "[1/2] NPM 构建..."
cd "$FRONTEND_DIR"
npm ci --no-audit --no-fund
npm run build
echo "✅ 构建完成"

# 2. 部署
echo "[2/2] 部署到 $NGINX_ROOT ..."
mkdir -p "$NGINX_ROOT"
rm -rf "$NGINX_ROOT"/*
cp -r dist/* "$NGINX_ROOT/"

echo ""
echo "✅ 前端部署完成"
echo ""
echo "  nginx -t && nginx -s reload"
echo ""
