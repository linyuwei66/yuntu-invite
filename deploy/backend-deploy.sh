# ============================================================
# 后端生产环境一键部署脚本 (Linux)
# ============================================================
#!/bin/bash
set -e

DEPLOY_DIR=/opt/yuntu-invite
BACKEND_DIR=$(cd "$(dirname "$0")/backend" && pwd)
PROFILE="${PROFILE:-prod}"

echo "====== 云途拉新系统后端打包部署 ======"

# 1. Maven 构建 JAR
echo "[1/3] Maven 构建..."
cd "$BACKEND_DIR"
mvn clean package -DskipTests -q
JAR=$(ls target/yuntu-invite*.jar | head -1)
echo "✅ 构建完成: $JAR"

# 2. 停止旧进程
echo "[2/3] 停止旧进程..."
systemctl stop yuntu-invite 2>/dev/null || true
sleep 2

# 3. 部署
echo "[3/3] 部署到 $DEPLOY_DIR ..."
mkdir -p "$DEPLOY_DIR"
cp -f "$JAR" "$DEPLOY_DIR/yuntu-invite.jar"
cp -f "$BACKEND_DIR/src/main/resources/application-prod.yml" "$DEPLOY_DIR/"
cp -f "$BACKEND_DIR/src/main/resources/application-dev.yml"  "$DEPLOY_DIR/"

# 权限
chown -R yuntu:yuntu "$DEPLOY_DIR" 2>/dev/null || true

# systemd reload + start
systemctl daemon-reload
systemctl start yuntu-invite
systemctl enable yuntu-invite

echo ""
echo "✅ 部署完成！"
echo ""
echo "  查看状态: systemctl status yuntu-invite"
echo "  查看日志: journalctl -u yuntu-invite -f"
echo "  重启:     systemctl restart yuntu-invite"
echo "  停止:     systemctl stop yuntu-invite"
echo ""
