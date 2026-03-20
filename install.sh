#!/bin/bash

echo "========================================"
echo "  巡检报告邮件自动化工具 - 安装程序"
echo "========================================"
echo ""

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# 检查 Python 3
echo "检查 Python 环境..."
if ! command -v python3 &> /dev/null; then
    echo "❌ 未找到 Python 3，请先安装 Python 3"
    echo "   安装方法：打开终端运行 xcode-select --install"
    exit 1
fi

PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
echo "✅ 检测到 Python $PYTHON_VERSION"

# 创建虚拟环境
echo ""
echo "创建虚拟环境..."
if [ ! -d "venv" ]; then
    python3 -m venv venv
    echo "✅ 虚拟环境创建成功"
else
    echo "✅ 虚拟环境已存在"
fi

# 激活虚拟环境
source venv/bin/activate

# 安装依赖
echo ""
echo "安装依赖包..."
pip install --upgrade pip --quiet
pip install -r requirements.txt --quiet

if [ $? -eq 0 ]; then
    echo "✅ 依赖安装成功"
else
    echo "❌ 依赖安装失败，请检查网络连接"
    exit 1
fi

# 配置环境变量
echo ""
echo "配置环境变量..."
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "✅ 已创建 .env 配置文件"
    echo ""
    echo "⚠️  请编辑 .env 文件，填入你的 AI API Key"
    echo "   路径: $SCRIPT_DIR/.env"
else
    echo "✅ .env 配置文件已存在"
fi

# 设置权限
chmod +x start.sh
chmod +x 巡检报告邮件自动化工具.app/Contents/MacOS/run

echo ""
echo "========================================"
echo "  ✅ 安装完成！"
echo "========================================"
echo ""
echo "使用方法："
echo "  方式一：双击「巡检报告邮件自动化工具.app」启动"
echo "  方式二：运行 ./start.sh 启动"
echo ""
echo "首次使用请先编辑 .env 文件配置 AI API Key"
echo ""
