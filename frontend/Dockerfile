# ========== 前端 Dockerfile (多阶段) ==========
# 位置: frontend/Dockerfile
# 运行时动态配置: Sealos 前端应用可设环境变量 API_BASE_URL 来指定后端地址
#                以后后端换域名 → 改环境变量 + Redeploy 即可, 不用重新 build 镜像

FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

FROM nginx:alpine
# 删掉默认站点
RUN rm -rf /usr/share/nginx/html/*
# 拷构建产物 (public/config.js 会被原样复制到 dist/)
COPY --from=build /app/dist /usr/share/nginx/html
# Nginx 配置
COPY nginx.conf /etc/nginx/conf.d/default.conf
# 启动脚本 - 运行时生成 config.js
COPY entrypoint.sh /docker-entrypoint-custom.sh
RUN chmod +x /docker-entrypoint-custom.sh

EXPOSE 80
# 用自定义 entrypoint 而不是直接 nginx
CMD ["/docker-entrypoint-custom.sh"]
