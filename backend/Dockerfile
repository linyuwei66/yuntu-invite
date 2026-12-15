# ===== 后端多阶段构建 Dockerfile =====
# 1) Maven 编译  →  2) 仅复制 JAR 到 JRE 镜像 (极小镜像)

# -------- Stage 1: 构建 --------
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /build
COPY pom.xml .
# 先下载依赖 (缓存层: pom.xml 不变就不用重新下载)
RUN mvn -B -q dependency:go-offline || true
# 拷源码
COPY src ./src
# 打包 (跳过测试)
RUN mvn -B -q -DskipTests package

# -------- Stage 2: 运行 --------
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# 时区
RUN apk add --no-cache tzdata \
    && cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime \
    && echo "Asia/Shanghai" > /etc/timezone \
    && apk del tzdata

# 从上一阶段复制 JAR
COPY --from=builder /build/target/*.jar app.jar

# 健康检查 (Zeabur 用来判断服务是否 ready)
HEALTHCHECK --interval=15s --timeout=3s --start-period=30s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/api/admin/dashboard || exit 1

# Zeabur 免费层资源紧张，限制 JVM
ENV JAVA_OPTS="-Xms256m -Xmx256m -XX:+UseSerialGC -Djava.security.egd=file:/dev/./urandom"

EXPOSE 8080

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
