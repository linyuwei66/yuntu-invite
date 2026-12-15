#!/bin/bash
# ============================================================
# 一键部署脚本（Linux）
# ============================================================

set -e

PROJECT_DIR=$(cd "$(dirname "$0")/.." && pwd)
FRONT_DIR="$PROJECT_DIR/frontend"
BACK_DIR="$PROJECT_DIR/backend"
DEPLOY_DIR="$PROJECT_DIR/deploy"
DIST_DIR="$DEPLOY_DIR/dist"
JAR_FILE="$DEPLOY_DIR/yuntu-invite.jar"

echo "=========== 云途拉新系统 部署 ==========="

# 1. 构建前端
echo "[1/3] 构建前端..."
cd "$FRONT_DIR"
npm install --no-audit --no-fund
npm run build
rm -rf "$DIST_DIR"
cp -r dist "$DIST_DIR"
echo "前端构建完成 → $DIST_DIR"

# 2. 构建后端
echo "[2/3] 构建后端..."
cd "$BACK_DIR"
mvn clean package -DskipTests
cp target/yuntu-invite.jar "$JAR_FILE"
echo "后端构建完成 → $JAR_FILE"

# 3. 输出部署指引
echo ""
echo "[3/3] 部署说明："
echo ""
echo "  前端静态文件：$DIST_DIR  →  放到 nginx root"
echo "  后端 jar：     $JAR_FILE  →  java -jar 启动"
echo ""
echo "  PostgreSQL: 初始化脚本 backend/src/main/resources/sql/init.sql"
echo "  Redis:       启动本地 redis-server"
echo ""
echo "  后端启动示例："
echo "    java -jar yuntu-invite.jar --spring.profiles.active=prod"
echo ""
echo "  Nginx 配置：deploy/nginx.conf"
echo ""
