#!/bin/bash

# 简化停止脚本 - 快速停止前后端应用
# 作者: Qwen Assistant
# 功能: 快速停止系统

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

print_message $BLUE "🛑 停止 WordMaster Pro 系统..."

# 获取脚本目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 建议使用优化版停止脚本
print_message $YELLOW "💡 提示: 使用 ./stop_app.sh 停止脚本可获得更好的进程管理和清理功能"

# 直接调用优化版停止脚本
exec ./stop_app.sh