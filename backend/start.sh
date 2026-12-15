# ============== 后端启动入口 (给 Zeabur 用) ==============
# 位置: backend/start.sh
# Maven 编译出 JAR → 如果还没有，就在 Zeabur 构建阶段自己 compile
#!/bin/bash
set -e

cd "$(dirname "$0")"

# 如果容器里没有 JAR，先编译（Zeabur 可以用 Maven 镜像做构建）
if [ ! -f target/yuntu-invite.jar ]; then
    echo "[build] 容器内没有预编译 JAR，开始 Maven 构建..."
    mvn -B -q -DskipTests package
fi

java ${JAVA_OPTS} -jar target/yuntu-invite.jar
