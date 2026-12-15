# ========== 前端 Dockerfile (多阶段) ==========
# 位置: frontend/Dockerfile
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN npm run build

FROM nginx:alpine
# 删掉默认站点
RUN rm -rf /usr/share/nginx/html/*
# 拷构建产物
COPY --from=build /app/dist /usr/share/nginx/html
# Nginx 配置 (注意: Zeabur 提供 HTTPS，不需要我们配证书)
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
