#!/bin/bash
# vin-rouge 测试入口: T0 语法检查 + 全量烟雾测试 (本项目单文件, 烟雾测试即 T1-T4)
# 用法: ./tests/run.sh [端口, 默认 9060]
#   PORT=9070 ./tests/run.sh        # 端口也可走环境变量
# 退出码: 烟雾测试的退出码 (0 全过, 1 有失败)
set -u
cd "$(dirname "$0")/.."
PORT="${1:-${PORT:-9060}}"
VENV_PY="./.venv/bin/python"

# T0: 语法检查
python3 -m py_compile app.py || exit 1
node --check static/index.html 2>/dev/null || {
  # node --check 不直接支持 .html, 改用 node 解析 <script> 段
  node -e "const fs=require('fs');const s=fs.readFileSync('static/index.html','utf8');new Function(s.match(/<script>([\s\S]*)<\/script>/)[1]);" || exit 1
}

# 备好虚拟环境 (没有就建, 有就直接用)
if [ ! -x "$VENV_PY" ]; then
  python3 -m venv .venv || exit 1
fi
./.venv/bin/pip install -q -r requirements.txt || exit 1

# 全量烟雾测试 (自己起 uvicorn, 用临时数据库, 测完自己关服务)
cleanup() {
  pkill -f "uvicorn app:app --host 127.0.0.1 --port ${PORT}" 2>/dev/null || true
}
trap cleanup EXIT
PORT="$PORT" "$VENV_PY" tests/smoke_test.py
