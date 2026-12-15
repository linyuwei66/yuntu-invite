# ============================================================
# 服务器端一键部署 (CentOS)
# 由 00-build-package.sh 打包后在服务器上执行
# ============================================================
#!/bin/bash
set -e

R='\033[0;31m'; G='\033[0;32m'; Y='\033[0;33m'; C='\033[0;36m'; N='\033[0m'
log()  { echo -e "${C}[部署]${N} $*"; }
ok()   { echo -e "${G}[OK]${N} $*"; }
warn() { echo -e "${Y}[WARN]${N} $*"; }
err()  { echo -e "${R}[ERR]${N} $*"; exit 1; }

DEPLOY_DIR=/opt/yuntu-invite

# ===== 1. 停旧服务 =====
log "停止旧服务..."
systemctl stop yuntu-invite 2>/dev/null || true
pkill -f 'yuntu-invite.jar' 2>/dev/null || true
sleep 2

# ===== 2. 部署后端 =====
log "部署后端 JAR..."
mkdir -p "$DEPLOY_DIR"
cp backend/*.jar "$DEPLOY_DIR/yuntu-invite.jar"
cp backend/application-prod.yml "$DEPLOY_DIR/"
cp backend/init.sql "$DEPLOY_DIR/"

# ===== 3. 部署前端 =====
log "部署前端静态文件..."
rm -rf /var/www/yuntu-invite
mkdir -p /var/www/yuntu-invite
cp -r frontend/* /var/www/yuntu-invite/

# ===== 4. systemd =====
log "配置 systemd..."
cp scripts/yuntu-invite.service /etc/systemd/system/

# 从环境变量注入密码（避免硬编码）
cat > "$DEPLOY_DIR/.env" <<EOF
DB_PASSWORD=${DB_PASSWORD:-postgres}
REDIS_PASSWORD=${REDIS_PASSWORD:-}
JWT_SECRET=${JWT_SECRET:-please-change-this-prod-secret-key-xxx}
EOF
chmod 600 "$DEPLOY_DIR/.env"

systemctl daemon-reload
systemctl enable yuntu-invite

# ===== 5. nginx =====
log "配置 Nginx..."
cp scripts/nginx.conf /etc/nginx/conf.d/yuntu-invite.conf
# CentOS 下 nginx user 是 nginx 不是 www-data
sed -i 's|user www-data|user nginx|g' /etc/nginx/conf.d/yuntu-invite.conf
# 用 127.0.0.1:8080 反代（后端 systemd 已经占住 8080）
sed -i 's|proxy_pass http://yuntu_backend|proxy_pass http://127.0.0.1:8080|g' /etc/nginx/conf.d/yuntu-invite.conf
rm -f /etc/nginx/conf.d/default.conf

# CentOS 默认 SELinux 阻止 nginx 反代 → 放行
setsebool -P httpd_can_network_connect 1 2>/dev/null || true
chcon -Rt httpd_sys_content_t /var/www/yuntu-invite 2>/dev/null || true
chcon -Rt httpd_sys_rw_content_t /var/lib/nginx 2>/dev/null || true

nginx -t 2>/dev/null && systemctl reload nginx || systemctl restart nginx

# ===== 6. 启动后端 =====
log "启动后端..."
systemctl start yuntu-invite
sleep 3

# ===== 7. 验证 =====
echo ""
log "健康检查..."
sleep 2

if systemctl is-active --quiet yuntu-invite; then
    ok "后端 systemd 服务运行中"
else
    err "后端启动失败！查看: journalctl -u yuntu-invite -n 50 --no-pager"
fi

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8080/api/admin/dashboard 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "401" ]; then
    ok "后端 API 响应: HTTP $HTTP_CODE"
else
    warn "后端 API 未就绪: HTTP $HTTP_CODE（可能还在启动，稍后再试）"
fi

NGINX_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1/ 2>/dev/null || echo "000")
if [ "$NGINX_CODE" = "200" ]; then
    ok "Nginx 前端响应: HTTP $NGINX_CODE"
else
    warn "Nginx 前端状态: HTTP $NGINX_CODE"
fi

IP=$(hostname -I | awk '{print $1}')
echo ""
echo -e "${G}============================================${N}"
echo -e "${G}  ✅ 部署完成！${N}"
echo -e "${G}============================================${N}"
echo ""
echo -e "  前端:      http://$IP/"
echo -e "  管理端:    http://$IP/admin    (admin / admin123)"
echo -e "  后端 API:  http://$IP/api/admin/dashboard"
echo ""
echo -e "  后端日志:  journalctl -u yuntu-invite -f"
echo -e "  Nginx日志: tail -f /var/log/nginx/{access,error}.log"
echo -e "  重启:      systemctl restart yuntu-invite"
echo ""
