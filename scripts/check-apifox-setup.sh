#!/bin/bash
# Apifox 环境检查脚本
# 用于检查 Apifox CLI 环境是否就绪

set -e

echo "🔍 检查 Apifox CLI 环境..."
echo ""

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查 Node.js
echo "📦 检查 Node.js..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node -v)
    echo -e "${GREEN}✓${NC} Node.js 已安装: $NODE_VERSION"
    
    # 检查版本是否 >= 16
    NODE_MAJOR=$(echo $NODE_VERSION | cut -d'v' -f2 | cut -d'.' -f1)
    if [ $NODE_MAJOR -lt 16 ]; then
        echo -e "${RED}✗${NC} Node.js 版本过低，需要 v16 或更高版本"
        exit 1
    fi
else
    echo -e "${RED}✗${NC} Node.js 未安装"
    echo "  请安装 Node.js: https://nodejs.org/"
    exit 1
fi

# 检查 npm
echo ""
echo "📦 检查 npm..."
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm -v)
    echo -e "${GREEN}✓${NC} npm 已安装: $NPM_VERSION"
else
    echo -e "${RED}✗${NC} npm 未安装"
    exit 1
fi

# 检查 Apifox CLI
echo ""
echo "🔧 检查 Apifox CLI..."
if command -v apifox &> /dev/null; then
    APIFOX_VERSION=$(apifox -v 2>/dev/null || echo "unknown")
    echo -e "${GREEN}✓${NC} Apifox CLI 已安装: $APIFOX_VERSION"
else
    echo -e "${YELLOW}⚠${NC} Apifox CLI 未安装"
    echo "  安装命令: npm install -g apifox-cli"
    echo "  或使用国内镜像: npm install -g apifox-cli --registry=https://registry.npmmirror.com/"
    exit 1
fi

# 检查登录状态
echo ""
echo "🔐 检查登录状态..."
if apifox whoami &> /dev/null; then
    USER_INFO=$(apifox whoami 2>/dev/null | jq -r '.data.user.email // "unknown"' 2>/dev/null || echo "unknown")
    echo -e "${GREEN}✓${NC} 已登录: $USER_INFO"
else
    echo -e "${YELLOW}⚠${NC} 未登录"
    echo "  登录命令: apifox login --with-token <你的API访问令牌>"
    echo "  获取令牌: Apifox Web 端 → 头像 → 账号设置 → API 访问令牌"
fi

# 检查项目配置
echo ""
echo "📁 检查项目配置..."
if [ -f ".apifox/settings.json" ]; then
    PROJECT_ID=$(jq -r '.projectId // "not set"' .apifox/settings.json 2>/dev/null || echo "not set")
    echo -e "${GREEN}✓${NC} 项目配置文件存在: projectId = $PROJECT_ID"
else
    echo -e "${YELLOW}⚠${NC} 项目配置文件不存在"
    echo "  创建命令: echo '{\"projectId\": <你的项目ID>}' > .apifox/settings.json"
fi

echo ""
echo "✅ 环境检查完成！"
echo ""
echo "📋 下一步操作:"
echo "  1. 如果未登录，请使用 apifox login --with-token <令牌> 登录"
echo "  2. 如果未安装 Apifox CLI，请使用 npm install -g apifox-cli 安装"
echo "  3. 如果需要创建项目配置，请使用 echo '{\"projectId\": <ID>}' > .apifox/settings.json"
