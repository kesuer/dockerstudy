#!/bin/bash

# Docker 学习项目启动脚本

echo "🐳 Docker 学习项目启动脚本"
echo "================================"

# 检查 Docker 是否安装
if ! command -v docker &> /dev/null; then
    echo "❌ 错误: 未找到 Docker，请先安装 Docker"
    exit 1
fi

# 检查 Docker Compose 是否安装
if ! command -v docker-compose &> /dev/null; then
    echo "❌ 错误: 未找到 Docker Compose，请先安装 Docker Compose"
    exit 1
fi

# 检查 Docker 服务是否运行
if ! docker info &> /dev/null; then
    echo "❌ 错误: Docker 服务未运行，请启动 Docker"
    exit 1
fi

echo "✅ Docker 环境检查通过"
echo ""

# 询问使用哪个配置文件
echo "请选择部署环境:"
echo "1) 本地开发环境 (localhost)"
echo "2) 生产环境 (需要配置服务器IP)"
read -p "请输入选项 (1 或 2): " choice

case $choice in
    1)
        COMPOSE_FILE="docker-compose.yml"
        echo "使用本地开发配置"
        ;;
    2)
        if [ ! -f "docker-compose.prod.yml" ]; then
            echo "❌ 错误: 未找到 docker-compose.prod.yml"
            echo "请先复制 docker-compose.prod.yml.example 为 docker-compose.prod.yml 并配置服务器IP"
            exit 1
        fi
        COMPOSE_FILE="docker-compose.prod.yml"
        echo "使用生产环境配置"
        ;;
    *)
        echo "❌ 无效选项，使用默认配置 (本地开发)"
        COMPOSE_FILE="docker-compose.yml"
        ;;
esac

echo ""
echo "开始构建和启动服务..."
echo ""

# 构建并启动服务
docker-compose -f $COMPOSE_FILE up -d --build

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 服务启动成功！"
    echo ""
    echo "服务信息:"
    echo "  - 前端: http://localhost:3000"
    echo "  - 后端 API: http://localhost:8080/api/stats"
    echo "  - 健康检查: http://localhost:8080/health"
    echo ""
    echo "查看日志: docker-compose -f $COMPOSE_FILE logs -f"
    echo "停止服务: docker-compose -f $COMPOSE_FILE down"
else
    echo ""
    echo "❌ 服务启动失败，请查看日志:"
    echo "docker-compose -f $COMPOSE_FILE logs"
    exit 1
fi

