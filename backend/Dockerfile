# 后端多阶段构建 Dockerfile
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app
# 拷入阿里云镜像 settings.xml
COPY settings.xml /root/.m2/settings.xml
COPY pom.xml .
COPY src ./src
# -B 批处理，-U 强制刷新 (镜像源不会 429 了)
RUN mvn -B -U -DskipTests clean package

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN apk add --no-cache tzdata \
    && cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime \
    && echo "Asia/Shanghai" > /etc/timezone \
    && apk del tzdata
COPY --from=builder /app/target/*.jar app.jar
ENV JAVA_OPTS="-Xms256m -Xmx256m -XX:+UseSerialGC"
EXPOSE 8080
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
