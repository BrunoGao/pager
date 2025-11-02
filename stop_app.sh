#!/bin/bash

# 统一停止脚本 - 一键停止前后端应用
# 作者: Qwen Assistant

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

print_message $BLUE "🛑 开始停止 WordMaster Pro 系统..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 停止后端
if [ -f ".backend.pid" ]; then
    BACKEND_PID=$(cat .backend.pid)
    if ps -p $BACKEND_PID > /dev/null 2>&1; then
        print_message $YELLOW "📡 正在停止后端服务 (PID: $BACKEND_PID)..."
        kill $BACKEND_PID 2>/dev/null || true
        sleep 2
        # 确保进程已经终止
        if ps -p $BACKEND_PID > /dev/null 2>&1; then
            print_message $YELLOW "⏳ 强制终止后端进程..."
            kill -9 $BACKEND_PID 2>/dev/null || true
        fi
        rm -f .backend.pid
        print_message $GREEN "✅ 后端服务已停止"
    else
        print_message $YELLOW "⚠️  后端进程 $BACKEND_PID 不存在"
        rm -f .backend.pid
    fi
else
    print_message $YELLOW "⚠️  未找到后端进程ID文件"
fi

# 停止前端
if [ -f ".frontend.pid" ]; then
    FRONTEND_PID=$(cat .frontend.pid)
    if ps -p $FRONTEND_PID > /dev/null 2>&1; then
        print_message $YELLOW "🎨 正在停止前端服务 (PID: $FRONTEND_PID)..."
        kill $FRONTEND_PID 2>/dev/null || true
        sleep 2
        # 确保进程已经终止
        if ps -p $FRONTEND_PID > /dev/null 2>&1; then
            print_message $YELLOW "⏳ 强制终止前端进程..."
            kill -9 $FRONTEND_PID 2>/dev/null || true
        fi
        rm -f .frontend.pid
        print_message $GREEN "✅ 前端服务已停止"
    else
        print_message $YELLOW "⚠️  前端进程不存在"
        rm -f .frontend.pid
    fi
else
    print_message $YELLOW "⚠️  未找到前端进程ID文件"
fi

# 清理端口占用（可选，通常不需要，因为kill已经处理了）
print_message $BLUE "🧹 清理工作完成！"

print_message $GREEN "🎉 WordMaster Pro 系统已完全停止！"