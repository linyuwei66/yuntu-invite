# ============================================================
# CentOS 8 / Stream 9 一键环境初始化脚本
# 必须用 root 执行
# 功能：安装 JDK 17 / Maven / PostgreSQL 16 / Redis / Nginx
# ============================================================
#!/bin/bash
set -e

# 颜色
R='\033[0;31m'; G='\033[0;32m'; Y='\033[0;33m'; C='\033[0;36m'; N='\033[0m'

log()  { echo -e "${C}[INFO]${N} $*"; }
ok()   { echo -e "${G}[OK]${N} $*"; }
warn() { echo -e "${Y}[WARN]${N} $*"; }
err()  { echo -e "${R}[ERR]${N} $*"; exit 1; }

echo ""
echo -e "${C}============================================${N}"
echo -e "${C}  云途拉新系统 - CentOS 环境一键初始化${N}"
echo -e "${C}============================================${N}"
echo ""

# 必须 root
[ "$(id -u)" = "0" ] || err "请用 root 执行: sudo bash $0"

# ====== 1. 系统更新 + 基础工具 ======
log "[1/7] 系统更新 + 基础工具..."
if command -v dnf &>/dev/null; then
    dnf update -y -q
    dnf install -y -q curl wget vim git unzip htop net-tools yum-utils
else
    yum update -y -q
    yum install -y -q curl wget vim git unzip htop net-tools yum-utils
fi
ok "基础工具安装完成"

# ====== 2. OpenJDK 17 ======
log "[2/7] 安装 OpenJDK 17..."
if java -version 2>&1 | grep -q '17\.'; then
    ok "JDK 17 已安装"
else
    if command -v dnf &>/dev/null; then
        dnf install -y -q java-17-openjdk java-17-openjdk-devel || err "JDK 安装失败"
    else
        yum install -y -q java-17-openjdk java-17-openjdk-devel || err "JDK 安装失败"
    fi
    # 配置 JAVA_HOME
    cat >> /etc/profile.d/java.sh <<'PROFILE'
export JAVA_HOME=$(dirname $(dirname $(readlink -f $(which java))))
export PATH=$JAVA_HOME/bin:$PATH
PROFILE
    chmod +x /etc/profile.d/java.sh
    ok "JDK 17 安装完成 → $(java -version 2>&1 | head -1)"
fi

# ====== 3. Maven 3.9.6 ======
log "[3/7] 安装 Maven 3.9.6..."
if mvn -version 2>&1 | grep -q '3\.9'; then
    ok "Maven 已安装"
else
    cd /tmp
    MAVEN_URL="https://dlcdn.apache.org/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.tar.gz"
    wget -q "$MAVEN_URL" -O maven.tar.gz || curl -sL "$MAVEN_URL" -o maven.tar.gz
    tar -xzf maven.tar.gz -C /opt/
    rm -f maven.tar.gz
    cat >> /etc/profile.d/maven.sh <<'PROFILE'
export MAVEN_HOME=/opt/apache-maven-3.9.6
export PATH=$MAVEN_HOME/bin:$PATH
PROFILE
    chmod +x /etc/profile.d/maven.sh
    ok "Maven 安装完成"
fi

# ====== 4. PostgreSQL 16 (PGDG 官方源) ======
log "[4/7] 安装 PostgreSQL 16..."
if psql --version 2>&1 | grep -q '16\.'; then
    ok "PostgreSQL 16 已安装"
else
    cd /tmp
    # CentOS 8
    if cat /etc/os-release | grep -qi 'centos.*8\|rocky.*8'; then
        wget -q "https://download.postgresql.org/pub/repos/yum/reporpms/EL-8-x86_64/pgdg-redhat-repo-latest.noarch.rpm" -O pgdg.rpm || \
            curl -sL "https://download.postgresql.org/pub/repos/yum/reporpms/EL-8-x86_64/pgdg-redhat-repo-latest.noarch.rpm" -o pgdg.rpm
    # CentOS 9 / Stream 9 / Rocky 9
    elif cat /etc/os-release | grep -qi 'centos.*9\|rocky.*9\|stream.*9'; then
        wget -q "https://download.postgresql.org/pub/repos/yum/reporpms/EL-9-x86_64/pgdg-redhat-repo-latest.noarch.rpm" -O pgdg.rpm || \
            curl -sL "https://download.postgresql.org/pub/repos/yum/repos/EL-9-x86_64/pgdg-redhat-repo-latest.noarch.rpm" -o pgdg.rpm
    else
        err "不支持的 CentOS 版本，请用 CentOS 8 或 Stream 9"
    fi
    rpm -Uvh pgdg.rpm 2>/dev/null || dnf install -y ./pgdg.rpm
    rm -f pgdg.rpm

    # CentOS 8 的问题：appstream 里自带 PG 模块要先 disable
    dnf -qy module disable postgresql 2>/dev/null || true
    dnf install -y postgresql16-server postgresql16 postgresql16-contrib || \
        yum install -y postgresql16-server postgresql16 postgresql16-contrib

    /usr/pgsql-16/bin/postgresql-16-setup initdb
    systemctl enable --now postgresql-16

    # 信任本地连接，方便密码登录
    sed -i 's|^host    all             all             127.0.0.1/32.*|host    all             all             127.0.0.1/32            trust|' \
        /var/lib/pgsql/16/data/pg_hba.conf
    sed -i 's|^host    all             all             ::1/128.*|host    all             all             ::1/128                 trust|' \
        /var/lib/pgsql/16/data/pg_hba.conf
    systemctl restart postgresql-16

    # 设置 postgres 密码
    sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'postgres';"

    ok "PostgreSQL 16 安装完成 → $(psql --version)"
fi

# ====== 5. Redis 7 ======
log "[5/7] 安装 Redis..."
if redis-server --version 2>&1 | grep -q 'v7'; then
    ok "Redis 已安装"
else
    # CentOS 官方源一般是 Redis 6，从 EPEL 装
    dnf install -y epel-release 2>/dev/null || yum install -y epel-release
    dnf install -y redis 2>/dev/null || yum install -y redis
    # 让 Redis 允许远程（仅内网用）
    sed -i 's/^bind .*/bind 127.0.0.1/' /etc/redis.conf
    systemctl enable --now redis
    ok "Redis 安装完成 → $(redis-cli ping)"
fi

# ====== 6. Nginx ======
log "[6/7] 安装 Nginx..."
if nginx -v 2>&1 | grep -q 'nginx'; then
    ok "Nginx 已安装"
else
    # CentOS AppStream 自带 nginx
    dnf install -y nginx 2>/dev/null || yum install -y nginx
    systemctl enable --now nginx
    # CentOS 默认 SELinux 是 Enforcing，允许 nginx 反代
    setsebool -P httpd_can_network_connect 1 2>/dev/null || true
    # 允许 nginx 读 /var/www 静态文件
    chcon -Rt httpd_sys_content_t /var/www 2>/dev/null || true
    ok "Nginx 安装完成"
fi

# ====== 7. 防火墙 ======
log "[7/7] 配置防火墙..."
if systemctl is-active --quiet firewalld; then
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --permanent --add-port=8080/tcp   # 临时调试用，生产可关
    firewall-cmd --reload
    ok "防火墙已开放 80/443/8080"
else
    warn "firewalld 未运行，如果有云厂商安全组需要手动放行"
fi

echo ""
echo -e "${G}============================================${N}"
echo -e "${G}  ✅ 环境初始化完成！${N}"
echo -e "${G}============================================${N}"
echo ""
echo -e "  服务器版本:  $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
echo -e "  JDK:         $(java -version 2>&1 | head -1)"
echo -e "  Maven:       $(source /etc/profile.d/maven.sh && mvn -version 2>&1 | head -1)"
echo -e "  PostgreSQL:  $(psql --version)"
echo -e "  Redis:       $(redis-cli ping)"
echo -e "  Nginx:       $(nginx -v 2>&1)"
echo ""
echo -e "  ⚠️  请退出当前 SSH 会话重新登录，让 PATH 环境变量生效"
echo ""
