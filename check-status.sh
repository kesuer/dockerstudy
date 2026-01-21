#!/bin/bash

echo "🔍 检查 Docker 服务状态..."
echo "================================"

# 检查 Docker 是否可用
if ! command -v docker &> /dev/null; then
    echo "❌ Docker 命令不可用"
    echo ""
    echo "请先执行："
    echo "1. 确保 Colima 已启动: colima start"
    echo "2. 重新加载 shell: source ~/.zprofile"
    exit 1
fi

echo "✅ Docker 命令可用"
echo ""

# 检查容器状态
echo "📦 容器状态："
docker ps -a | grep docker-study || echo "  未找到 docker-study 相关容器"
echo ""

# 检查端口占用
echo "🔌 端口占用情况："
echo "  端口 3000:"
lsof -i :3000 2>/dev/null || echo "    未占用或无法检查"
echo "  端口 8080:"
lsof -i :8080 2>/dev/null || echo "    未占用或无法检查"
echo ""

# 检查前端容器日志
echo "📋 前端容器日志（最后 20 行）："
docker logs docker-study-frontend --tail=20 2>&1 || echo "  无法获取日志（容器可能未运行）"
echo ""

# 检查后端容器日志
echo "📋 后端容器日志（最后 20 行）："
docker logs docker-study-backend --tail=20 2>&1 || echo "  无法获取日志（容器可能未运行）"
echo ""

# 提供建议
echo "💡 建议操作："
echo "1. 如果容器未运行，执行: docker-compose up -d"
echo "2. 如果端口被占用，检查是否有其他服务在使用这些端口"
echo "3. 查看完整日志: docker-compose logs -f"

