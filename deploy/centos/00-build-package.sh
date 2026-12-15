# ============================================================
# 本地打包 (Windows / Mac / Linux 均可)
# 产出: deploy/yuntu-invite.tar.gz  一键上传到服务器
# ============================================================
#!/bin/bash
set -e

R='\033[0;31m'; G='\033[0;32m'; Y='\033[0;33m'; C='\033[0;36m'; N='\033[0m'
log() { echo -e "${C}[打包]${N} $*"; }

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$PROJECT_ROOT/deploy/_stage"

echo -e "${C}============================================${N}"
echo -e "${C}  云途拉新系统 - 本地打包${N}"
echo -e "${C}============================================${N}"

# ===== 检查工具 =====
command -v java >/dev/null 2>&1 || err "需要 Java 17"
command -v mvn  >/dev/null 2>&1 || err "需要 Maven"
command -v node >/dev/null 2>&1 || err "需要 Node.js"

# ===== 清理上次产物 =====
rm -rf "$STAGE"
mkdir -p "$STAGE/backend" "$STAGE/frontend" "$STAGE/scripts"

# ===== 后端 =====
log "后端 Maven 构建..."
cd "$PROJECT_ROOT/backend"
mvn clean package -DskipTests -q || err "Maven 构建失败"
JAR=$(ls target/yuntu-invite*.jar | head -1)
cp "$JAR" "$STAGE/backend/"
cp src/main/resources/application-prod.yml "$STAGE/backend/"
cp src/main/resources/sql/init.sql "$STAGE/backend/"
ok "后端 JAR: $JAR"

# ===== 前端 =====
log "前端 NPM 构建..."
cd "$PROJECT_ROOT/frontend"
npm ci --no-audit --no-fund 2>/dev/null || npm install --no-audit --no-fund
npm run build || err "Vite 构建失败"
cp -r dist/* "$STAGE/frontend/"
ok "前端 dist 构建完成"

# ===== 部署脚本 =====
cp "$PROJECT_ROOT/deploy/centos/03-deploy-all.sh" "$STAGE/scripts/deploy.sh"
cp "$PROJECT_ROOT/deploy/systemd/yuntu-invite.service" "$STAGE/scripts/"
cp "$PROJECT_ROOT/deploy/nginx.conf" "$STAGE/scripts/"
# 修复 Windows CRLF → Unix LF
sed -i 's/\r$//' "$STAGE/scripts/deploy.sh" "$STAGE/scripts/yuntu-invite.service"

# ===== 打包 =====
cd "$STAGE"
TAR_NAME="yuntu-invite-$(date +%Y%m%d-%H%M%S).tar.gz"
tar --exclude='._*' --exclude='*.DS_Store' -czf "$PROJECT_ROOT/deploy/$TAR_NAME" backend frontend scripts
rm -rf "$STAGE"

echo ""
echo -e "${G}============================================${N}"
echo -e "${G}  ✅ 打包完成！${N}"
echo -e "${G}============================================${N}"
echo ""
echo -e "  产物: ${Y}deploy/$TAR_NAME${N}"
echo -e "  大小: $(du -sh "$PROJECT_ROOT/deploy/$TAR_NAME" | cut -f1)"
echo ""
echo -e "  上传并部署:"
echo -e "    scp deploy/$TAR_NAME root@<服务器IP>:/tmp/"
echo -e "    ssh root@<服务器IP> \"cd /opt && mkdir -p yuntu-invite && cd yuntu-invite && tar xzf /tmp/$TAR_NAME && bash scripts/deploy.sh\""
echo ""
