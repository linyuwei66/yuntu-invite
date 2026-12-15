# 后端多阶段构建 Dockerfile
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app
# 先单独 COPY pom.xml，利用 Docker 层缓存
COPY pom.xml .
# 拷源码
COPY src ./src
# 编译打包 (不跑测试)
RUN mvn -B -DskipTests clean package

# 运行层：只用 JRE，镜像小
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN apk add --no-cache tzdata \
    && cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime \
    && echo "Asia/Shanghai" > /etc/timezone \
    && apk del tzdata
# 从 builder 层拷 spring-boot 可执行 JAR
COPY --from=builder /app/target/*.jar app.jar
ENV JAVA_OPTS="-Xms256m -Xmx256m -XX:+UseSerialGC"
EXPOSE 8080
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
