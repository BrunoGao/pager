#!/bin/bash

# 状态检查脚本 - 检查应用运行状态
# 作者: Qwen Assistant

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

print_message $BLUE "🔍 WordMaster Pro 系统状态检查"
echo "================================"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 加载环境变量
if [ -f ".env" ]; then
    export $(grep -v '^#' .env | xargs)
    BACKEND_PORT=${BACKEND_PORT:-8888}
    FRONTEND_PORT=${FRONTEND_PORT:-3008}
else
    BACKEND_PORT=8888
    FRONTEND_PORT=3008
fi

# 检查后端状态
print_message $BLUE "📡 后端服务状态 (端口: $BACKEND_PORT):"
if [ -f ".backend.pid" ]; then
    BACKEND_PID=$(cat .backend.pid)
    if ps -p $BACKEND_PID > /dev/null 2>&1; then
        print_message $GREEN "  ✅ 后端进程运行中 (PID: $BACKEND_PID)"
        # 尝试访问API文档
        if curl -s "http://localhost:$BACKEND_PORT/docs" > /dev/null 2>&1; then
            print_message $GREEN "  ✅ API服务可访问"
        else
            print_message $YELLOW "  ⚠️  API服务可能未就绪"
        fi
    else
        print_message $RED "  ❌ 后端进程未运行 (PID: $BACKEND_PID)"
    fi
else
    print_message $RED "  ❌ 后端进程未启动"
fi

echo ""

# 检查前端状态
print_message $BLUE "🎨 前端服务状态 (端口: $FRONTEND_PORT):"
if [ -f ".frontend.pid" ]; then
    FRONTEND_PID=$(cat .frontend.pid)
    if ps -p $FRONTEND_PID > /dev/null 2>&1; then
        print_message $GREEN "  ✅ 前端进程运行中 (PID: $FRONTEND_PID)"
        # 尝试访问 frontend
        if curl -s "http://localhost:$FRONTEND_PORT" > /dev/null 2>&1; then
            print_message $GREEN "  ✅ 前端服务可访问"
        else
            print_message $YELLOW "  ⚠️  前端服务可能未就绪"
        fi
    else
        print_message $RED "  ❌ 前端进程未运行 (PID: $FRONTEND_PID)"
    fi
else
    print_message $RED "  ❌ 前端进程未启动"
fi

echo ""

# 检查日志文件
print_message $BLUE "📋 日志文件信息:"
if [ -f "backend.log" ]; then
    BACKEND_LOG_SIZE=$(du -h backend.log | cut -f1)
    print_message $BLUE "  后端日志: $(pwd)/backend.log ($BACKEND_LOG_SIZE)"
    print_message $BLUE "  最后5行日志:"
    tail -5 backend.log | sed 's/^/    /'
else
    print_message $YELLOW "  后端日志: 不存在"
fi

if [ -f "frontend.log" ]; then
    FRONTEND_LOG_SIZE=$(du -h frontend.log | cut -f1)
    print_message $BLUE "  前端日志: $(pwd)/frontend.log ($FRONTEND_LOG_SIZE)"
    print_message $BLUE "  最后5行日志:"
    tail -5 frontend.log | sed 's/^/    /'
else
    print_message $YELLOW "  前端日志: 不存在"
fi

echo ""

# 检查数据库连接 (if psql is available)
if command -v psql &> /dev/null; then
    DATABASE_URL=$(grep -v '^#' .env 2>/dev/null | grep DATABASE_URL | cut -d'=' -f2- 2>/dev/null || echo "postgresql://postgres:postgres@localhost:5432/wordmaster")
    DB_HOST=$(echo $DATABASE_URL | sed -n 's/.*@//p' | cut -d':' -f1)
    DB_PORT=$(echo $DATABASE_URL | sed -n 's/.*://p' | cut -d'/' -f1)
    print_message $BLUE "🗄️  数据库状态 (Host: $DB_HOST, Port: $DB_PORT):"
    if [ "$DB_HOST" == "localhost" ] || [ "$DB_HOST" == "127.0.0.1" ]; then
        if lsof -i :$DB_PORT | grep LISTEN > /dev/null 2>&1; then
            print_message $GREEN "  ✅ PostgreSQL 服务运行正常"
        else
            print_message $YELLOW "  ⚠️  PostgreSQL 服务未运行"
        fi
    else
        print_message $GREEN "  ✅ 数据库配置: $DATABASE_URL"
    fi
fi

echo ""
print_message $GREEN "🎉 检查完成！"