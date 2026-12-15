# ============================================================
# 数据库初始化 (CentOS 生产)
# ============================================================
#!/bin/bash
set -e
source /etc/profile.d/java.sh 2>/dev/null || true

PG_USER="postgres"
PG_PASS="${PG_PASS:-postgres}"
PG_DB="yuntu"

R='\033[0;31m'; G='\033[0;32m'; C='\033[0;36m'; N='\033[0m'
log() { echo -e "${C}[DB]${N} $*"; }

SQL_FILE="$(dirname "$0")/../backend/src/main/resources/sql/init.sql"
if [ ! -f "$SQL_FILE" ]; then
    # 如果是在服务器上执行但没有后端代码，用 deploy 目录下的
    SQL_FILE="/opt/yuntu-invite/init.sql"
fi

log "创建数据库 $PG_DB ..."
sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='$PG_DB'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE DATABASE $PG_DB WITH ENCODING 'UTF8';"

log "导入表结构..."
sudo -u postgres psql -d "$PG_DB" -f "$SQL_FILE"
echo -e "${G}✅ 数据库初始化完成${N}"
