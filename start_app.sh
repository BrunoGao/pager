#!/bin/bash

# 统一启动脚本 - 一键启动前后端应用
# 作者: Qwen Assistant
# 功能: 自动设置环境、启动后端和前端、管理进程

set -e  # 遇到错误立即退出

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

# 检查端口是否被占用
check_port() {
    local port=$1
    if lsof -i :$port > /dev/null 2>&1; then
        print_message $YELLOW "⚠️  端口 $port 已被占用"
        return 0
    else
        return 1
    fi
}

# 生成随机可用端口
get_available_port() {
    local start_port=$1
    local port=$start_port
    while lsof -i :$port > /dev/null 2>&1; do
        port=$((port + 1))
    done
    echo $port
}

print_message $BLUE "🚀 开始启动 WordMaster Pro 系统..."

# 检查 Python 和 Node.js
if ! command -v python3 &> /dev/null; then
    print_message $RED "❌ Python3 未安装，请先安装 Python 3.8+"
    exit 1
fi

if ! command -v node &> /dev/null; then
    print_message $RED "❌ Node.js 未安装，请先安装 Node.js 16+"
    exit 1
fi

if ! command -v npm &> /dev/null; then
    print_message $RED "❌ npm 未安装，请先安装 Node.js 16+ (包含npm)"
    exit 1
fi

# 准备工作目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 加载环境变量
if [ -f ".env" ]; then
    print_message $BLUE "🔧 加载环境变量配置..."
    export $(grep -v '^#' .env | xargs)
    BACKEND_PORT=${BACKEND_PORT:-8888}
    FRONTEND_PORT=${FRONTEND_PORT:-3008}
    DATABASE_URL=${DATABASE_URL:-"postgresql://postgres:postgres@localhost:5432/wordmaster"}
else
    print_message $YELLOW "⚠️  未找到 .env 文件，使用默认配置"
    BACKEND_PORT=8888
    FRONTEND_PORT=3008
    DATABASE_URL="postgresql://postgres:postgres@localhost:5432/wordmaster"
fi

print_message $BLUE "🔧 使用配置信息:"
print_message $GREEN "   后端端口: $BACKEND_PORT"
print_message $GREEN "   前端端口: $FRONTEND_PORT"
print_message $GREEN "   数据库: $DATABASE_URL"

# 检查并创建后端虚拟环境
print_message $BLUE "🔧 检查后端环境..."
if [ ! -d "backend/venv" ]; then
    print_message $YELLOW "⚠️  检测到虚拟环境不存在，正在创建..."
    python3 -m venv backend/venv
    print_message $GREEN "✅ 虚拟环境创建成功"
fi

# 激活虚拟环境并检查依赖
source backend/venv/bin/activate

# 检查依赖是否已安装
if ! python -c "import fastapi, uvicorn, sqlalchemy, pydantic, jwt, bcrypt, pandas, fitz, dotenv" > /dev/null 2>&1; then
    print_message $YELLOW "⚠️  检测到依赖未完全安装，正在安装..."
    cd backend
    if [ ! -f "requirements.txt" ]; then
        print_message $RED "❌ requirements.txt 不存在"
        exit 1
    fi
    
    pip install --upgrade pip
    pip install -r requirements.txt
    
    # 确保安装了 PyMuPDF
    pip install PyMuPDF
    cd ..
    print_message $GREEN "✅ 依赖安装完成"
else
    print_message $GREEN "✅ 后端依赖已安装"
fi

# 检查并清理之前的进程
print_message $BLUE "🧹 检查并清理之前的进程..."
if [ -f ".backend.pid" ]; then
    OLD_BACKEND_PID=$(cat .backend.pid)
    if ps -p $OLD_BACKEND_PID > /dev/null 2>&1; then
        print_message $YELLOW "⚠️  发现已存在的后端进程 $OLD_BACKEND_PID，正在停止..."
        kill $OLD_BACKEND_PID
    fi
    rm .backend.pid
fi

if [ -f ".frontend.pid" ]; then
    OLD_FRONTEND_PID=$(cat .frontend.pid)
    if ps -p $OLD_FRONTEND_PID > /dev/null 2>&1; then
        print_message $YELLOW "⚠️  发现已存在的前端进程 $OLD_FRONTEND_PID，正在停止..."
        kill $OLD_FRONTEND_PID
    fi
    rm .frontend.pid
fi

# 检查端口占用情况
if check_port $BACKEND_PORT; then
    print_message $YELLOW "⚠️  后端端口 $BACKEND_PORT 被占用，尝试寻找可用端口..."
    BACKEND_PORT=$(get_available_port 8888)
    print_message $YELLOW "ℹ️  使用后端端口: $BACKEND_PORT"
fi

if check_port $FRONTEND_PORT; then
    print_message $YELLOW "⚠️  前端端口 $FRONTEND_PORT 被占用，尝试寻找可用端口..."
    FRONTEND_PORT=$(get_available_port 3008)
    print_message $YELLOW "ℹ️  使用前端端口: $FRONTEND_PORT"
fi

# 检查PostgreSQL数据库连接
print_message $BLUE "🔍 检查PostgreSQL数据库连接..."
if ! command -v psql &> /dev/null; then
    print_message $YELLOW "⚠️  psql 未安装，跳过数据库连接检查"
else
    DB_HOST=$(echo $DATABASE_URL | sed -n 's/.*@//p' | cut -d':' -f1)
    DB_PORT=$(echo $DATABASE_URL | sed -n 's/.*://p' | cut -d'/' -f1)
    if [ "$DB_HOST" == "localhost" ] || [ "$DB_HOST" == "127.0.0.1" ]; then
        if ! lsof -i :$DB_PORT | grep LISTEN > /dev/null 2>&1; then
            print_message $YELLOW "⚠️  PostgreSQL 服务未在端口 $DB_PORT 上运行"
        else
            print_message $GREEN "✅ PostgreSQL 服务运行正常"
        fi
    fi
fi

# 启动后端
print_message $BLUE "📡 启动后端服务 (端口: $BACKEND_PORT)..."
cd backend
nohup uvicorn main:app --host 0.0.0.0 --port $BACKEND_PORT > backend.log 2>&1 &
BACKEND_PID=$!
echo $BACKEND_PID > ../.backend.pid
print_message $GREEN "✅ 后端已启动 (PID: $BACKEND_PID, 端口: $BACKEND_PORT)"

# 等待后端启动
print_message $BLUE "⏳ 等待后端服务启动..."
sleep 5

# 验证后端是否成功启动
if ! kill -0 $BACKEND_PID 2>/dev/null; then
    print_message $RED "❌ 后端启动失败，请检查 backend.log 文件"
    exit 1
else
    if curl -s "http://localhost:$BACKEND_PORT/docs" > /dev/null; then
        print_message $GREEN "✅ 后端API服务运行正常"
    else
        print_message $YELLOW "⚠️  后端进程运行中，但API可能未完全就绪 (继续启动前端)"
    fi
fi

# 启动前端
print_message $BLUE "🎨 启前端服务 (端口: $FRONTEND_PORT)..."
cd ../frontend

# 检查是否已安装前端依赖
if [ ! -d "node_modules" ]; then
    print_message $YELLOW "⚠️  检测到 node_modules 不存在，正在安装依赖..."
    npm install
    print_message $GREEN "✅ 前端依赖安装完成"
fi

# 确保环境变量文件包含正确的端口 - 从.env.development读取并更新端口
if [ -f ".env.development" ]; then
    # 更新 .env.development with the correct backend port
    sed -i.bak "s|VITE_BACKEND_PORT=.*|VITE_BACKEND_PORT=$BACKEND_PORT|" .env.development 2>/dev/null || true
    sed -i.bak "s|VITE_SERVER_PORT=.*|VITE_SERVER_PORT=$FRONTEND_PORT|" .env.development 2>/dev/null || true
else
    # Create .env.development if it doesn't exist
    cat > .env.development << EOF
# 开发环境配置
NODE_ENV=development
VITE_MODE=development

# API配置 - 开发环境使用代理
VITE_API_BASE_URL=/api
VITE_FILE_BASE_URL=/api
VITE_WS_BASE_URL=ws://localhost:$BACKEND_PORT/ws

# 后端服务地址 (仅用于代理配置)
VITE_BACKEND_HOST=localhost
VITE_BACKEND_PORT=$BACKEND_PORT

# 调试配置
VITE_DEBUG=true
VITE_LOG_LEVEL=debug
VITE_SERVER_PORT=$FRONTEND_PORT
EOF
    print_message $GREEN "✅ 创建了前端环境配置文件"
fi

# 启动前端 - explicitly specify the port for Vite
nohup npm run dev -- --port $FRONTEND_PORT > frontend.log 2>&1 &
FRONTEND_PID=$!
echo $FRONTEND_PID > ../.frontend.pid
print_message $GREEN "✅ 前端已启动 (PID: $FRONTEND_PID, 端口: $FRONTEND_PORT)"

# 等待前端启动
print_message $BLUE "⏳ 等待前端服务启动..."
sleep 8

# 验证前端是否成功启动
if ! kill -0 $FRONTEND_PID 2>/dev/null; then
    print_message $RED "❌ 前端启动失败，请检查 frontend.log 文件"
    exit 1
else
    if curl -s "http://localhost:$FRONTEND_PORT" > /dev/null; then
        print_message $GREEN "✅ 前端服务运行正常"
    else
        print_message $YELLOW "⚠️  前端进程运行中，但可能需要更多时间启动"
    fi
fi

# 显示启动完成信息
print_message $GREEN "🎉 WordMaster Pro 系统启动成功！"

echo ""
print_message $BLUE "📝 访问地址:"
print_message $GREEN "📖 前端访问地址: http://localhost:$FRONTEND_PORT"
print_message $GREEN "🔧 后端 API 地址: http://localhost:$BACKEND_PORT"
print_message $GREEN "📚 API 文档: http://localhost:$BACKEND_PORT/docs"
echo ""

print_message $BLUE "📋 进程信息:"
print_message $GREEN "📡 后端进程 PID: $(cat .backend.pid)"
print_message $GREEN "🎨 前端进程 PID: $(cat .frontend.pid)"
echo ""

print_message $YELLOW "💡 提示: 使用 ./stop_app.sh 停止应用程序"
print_message $YELLOW "📋 日志文件: backend.log 和 frontend.log"

# 后台运行，不阻塞终端
print_message $BLUE "✅ 应用程序已在后台运行"