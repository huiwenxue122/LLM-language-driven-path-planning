#!/bin/bash
# 创建全新的仓库，只保留用户自己的文件

set -e

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 创建全新的GitHub仓库（只保留你的文件）${NC}"
echo ""

# 原项目目录
SOURCE_DIR="/Users/claire/co-robot-pathfinding"

# 新项目目录
NEW_DIR="/Users/claire/co-robot-pathfinding-clean"

# 如果新目录已存在，询问是否删除
if [ -d "$NEW_DIR" ]; then
    echo -e "${YELLOW}⚠️  目录 $NEW_DIR 已存在${NC}"
    read -p "是否删除并重新创建? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$NEW_DIR"
        echo -e "${GREEN}✅ 已删除旧目录${NC}"
    else
        echo -e "${RED}❌ 操作取消${NC}"
        exit 1
    fi
fi

# 创建新目录
mkdir -p "$NEW_DIR"
cd "$NEW_DIR"

echo -e "${GREEN}📁 创建新目录: $NEW_DIR${NC}"
echo ""

# 定义要保留的文件和目录（用户自己创建的）
KEEP_DIRS=(
    "nav_world"           # 你的MAPF实现
    "llm_interface"       # 你的LLM控制接口
    "my_demos"            # 你的演示
    "docs"                # 你的文档
    "results"              # 你的结果文件
)

KEEP_FILES=(
    "README.md"           # 你的README
    "requirements.txt"    # 依赖文件
    "setup.py"            # 安装脚本
    ".gitignore"          # Git忽略文件
    "environment.yml"     # 环境配置
)

# 定义要排除的原项目文件和目录
EXCLUDE_DIRS=(
    "rocobench"           # 原项目的rocobench
    "real_world"          # 原项目的real_world
    "prompting"            # 原项目的prompting
    "roco"                 # 原项目的roco
    "data"                 # 原项目的数据
    ".cursor"              # Cursor配置
    ".git"                 # Git历史
    "__pycache__"          # Python缓存
)

EXCLUDE_FILES=(
    "custom_navigation_task.py"    # 原项目的文件
    "custom_navigation.xml"        # 原项目的文件
    "run_dialog.py"                # 原项目的文件
    "method.jpeg"                   # 原项目的文件
    "teaser.jpg"                    # 原项目的文件
    "teaser.jpeg"                   # 原项目的文件
    "openai_key.json"               # API密钥（不应该提交）
    "robot_navigation_animation.mp4" # 重复文件
    "robot_navigation_trajectory.png" # 重复文件
)

echo -e "${GREEN}📋 复制文件...${NC}"

# 复制保留的目录
for dir in "${KEEP_DIRS[@]}"; do
    if [ -d "$SOURCE_DIR/$dir" ]; then
        echo "  ✅ 复制目录: $dir"
        cp -r "$SOURCE_DIR/$dir" "$NEW_DIR/"
    fi
done

# 复制保留的文件
for file in "${KEEP_FILES[@]}"; do
    if [ -f "$SOURCE_DIR/$file" ]; then
        echo "  ✅ 复制文件: $file"
        cp "$SOURCE_DIR/$file" "$NEW_DIR/"
    fi
done

# 复制其他文件（排除原项目的文件）
echo ""
echo -e "${GREEN}📋 检查其他文件...${NC}"
cd "$SOURCE_DIR"
find . -maxdepth 1 -type f ! -name ".*" | while read file; do
    filename=$(basename "$file")
    skip=false
    
    # 检查是否在排除列表
    for exclude in "${EXCLUDE_FILES[@]}"; do
        if [ "$filename" == "$exclude" ]; then
            skip=true
            break
        fi
    done
    
    # 检查是否已经在KEEP_FILES中
    for keep in "${KEEP_FILES[@]}"; do
        if [ "$filename" == "$keep" ]; then
            skip=true
            break
        fi
    done
    
    if [ "$skip" == false ]; then
        echo "  ✅ 复制文件: $filename"
        cp "$file" "$NEW_DIR/"
    else
        echo "  ⏭️  跳过文件: $filename (原项目文件)"
    fi
done

# 创建新的LICENSE文件（只包含你的版权）
echo ""
echo -e "${GREEN}📝 创建新的LICENSE文件...${NC}"
cat > "$NEW_DIR/LICENSE" << 'EOF'
MIT License

Copyright (c) 2024 Claire Xue

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF
echo "  ✅ LICENSE文件已创建"

# 初始化Git仓库
echo ""
echo -e "${GREEN}🔧 初始化Git仓库...${NC}"
cd "$NEW_DIR"
git init
git branch -M main

# 配置Git用户（如果需要）
if ! git config user.name &> /dev/null; then
    git config user.name "Claire Xue"
    git config user.email "huiwen_xue@brown.edu"
fi

# 添加所有文件
git add .

# 创建初始commit
echo ""
echo -e "${GREEN}📝 创建初始commit...${NC}"
git commit -m "Initial commit: Language-Driven Multi-Robot Path Planning with MAPF and LLM Control

Features:
- Multi-Agent Path Finding (MAPF) with Priority Planning
- Natural language control via LLM (GPT-4o)
- Real-time 3D visualization with MuJoCo
- Comprehensive documentation and learning guides

This is a standalone project for multi-robot navigation with collision-free path planning."

echo ""
echo -e "${GREEN}✅ 新仓库创建完成！${NC}"
echo ""
echo -e "${YELLOW}📋 下一步操作：${NC}"
echo "  1. 在GitHub上创建一个新的空仓库"
echo "  2. 运行以下命令连接到新仓库："
echo ""
echo -e "${GREEN}     cd $NEW_DIR${NC}"
echo -e "${GREEN}     git remote add origin <your-new-repo-url>${NC}"
echo -e "${GREEN}     git push -u origin main${NC}"
echo ""
echo -e "${YELLOW}⚠️  注意：${NC}"
echo "  - 新仓库只包含你自己的文件"
echo "  - 没有原项目的Git历史"
echo "  - 只有你一个contributor"
echo "  - LICENSE已更新为你的版权"
echo ""

