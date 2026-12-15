#!/bin/sh
# ===== 前端 Docker 容器启动脚本 =====
# 作用: 从环境变量 API_BASE_URL 读取后端地址, 生成 config.js
# 以后后端重建换域名 → Sealos 前端改 API_BASE_URL 环境变量 + Redeploy 即可
#       完全不用重新 build 前端镜像!

set -e

# 1. 从环境变量读后端地址, 默认给个占位方便调试
API_BASE_URL="${API_BASE_URL:-https://placeholder-placeholder.sealoshzh.site/api}"

# 2. 生成 /usr/share/nginx/html/config.js (Nginx 静态目录)
cat > /usr/share/nginx/html/config.js <<EOF
// 运行时配置 - 由 entrypoint.sh 生成于 $(date -u)
window.__API_BASE_URL__ = "${API_BASE_URL}";
EOF

echo "✅ API Base URL 已设置为: ${API_BASE_URL}"

# 3. 启动 Nginx (exec 让它成为 PID 1, 正确接收信号)
exec nginx -g 'daemon off;'
