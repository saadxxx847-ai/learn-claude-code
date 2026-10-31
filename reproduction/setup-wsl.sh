#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$ROOT_DIR/learn-claude-code"
VENV_DIR="$ROOT_DIR/wsl-venv"

echo "[1/5] 检查 WSL 和项目目录"
if ! grep -qi microsoft /proc/version; then
    echo "错误：请在 Ubuntu (WSL) 窗口中运行本脚本。"
    exit 1
fi

if [[ ! -f "$PROJECT_DIR/requirements.txt" ]]; then
    echo "错误：没有找到 $PROJECT_DIR/requirements.txt"
    exit 1
fi

echo "[2/5] 检查 Python 版本"
if ! command -v python3 >/dev/null 2>&1; then
    echo "错误：Ubuntu 中没有 python3。"
    echo "请先运行：sudo apt update && sudo apt install python3 python3-venv"
    exit 1
fi

python3 -c 'import sys; assert sys.version_info >= (3, 10), f"需要 Python 3.10 或更高版本，当前是 {sys.version.split()[0]}"'
python3 --version

echo "[3/5] 创建或复用 Linux 虚拟环境"
if [[ ! -x "$VENV_DIR/bin/python" ]]; then
    if ! python3 -m venv --copies "$VENV_DIR"; then
        echo "创建虚拟环境失败。Ubuntu 可能缺少 python3-venv。"
        echo "请先运行：sudo apt update && sudo apt install python3-venv"
        echo "安装后，再次运行本脚本。"
        exit 1
    fi
fi

if ! "$VENV_DIR/bin/python" -m pip --version >/dev/null 2>&1; then
    echo "检测到虚拟环境缺少 pip，正在原地补全"
    "$VENV_DIR/bin/python" -m ensurepip --upgrade
fi

echo "[4/5] 安装项目依赖（不会调用模型）"
"$VENV_DIR/bin/python" -m pip install -r "$PROJECT_DIR/requirements.txt"

echo "[5/5] 验证依赖"
"$VENV_DIR/bin/python" -c 'import anthropic, dotenv, yaml; print("依赖导入成功")'

echo
echo "WSL 项目环境已经准备好。"
echo "虚拟环境：$VENV_DIR"
echo "项目源码：$PROJECT_DIR"
echo "下一步："
echo "  source \"$VENV_DIR/bin/activate\""
echo "  cd \"$PROJECT_DIR\""
echo "  python s03_permission/code.py"
