#!/bin/bash

echo "🔍 诊断后端服务问题..."
echo "================================"

# 检查容器状态
echo "1. 检查后端容器状态:"
docker ps -a | grep docker-study-backend || echo "   ❌ 容器不存在"
echo ""

# 检查容器是否在运行
echo "2. 检查容器运行状态:"
if docker ps | grep -q docker-study-backend; then
    echo "   ✅ 容器正在运行"
else
    echo "   ❌ 容器未运行"
    echo ""
    echo "   尝试启动容器:"
    docker-compose up -d backend
fi
echo ""

# 查看后端日志
echo "3. 后端容器日志（最后30行）:"
docker logs docker-study-backend --tail=30 2>&1 || echo "   ❌ 无法获取日志"
echo ""

# 检查端口映射
echo "4. 检查端口 8080:"
if lsof -i :8080 2>/dev/null | grep -q LISTEN; then
    echo "   ✅ 端口 8080 正在监听"
    lsof -i :8080
else
    echo "   ❌ 端口 8080 未监听"
fi
echo ""

# 测试容器内部连接
echo "5. 测试容器内部连接:"
docker exec docker-study-backend wget -qO- http://localhost:8080/health 2>&1 || echo "   ❌ 容器内部无法访问"
echo ""

# 检查 Docker 网络
echo "6. 检查 Docker 网络:"
docker network inspect dockerstudy_app-network 2>/dev/null | grep -A 5 "docker-study-backend" || echo "   ⚠️  网络信息获取失败"
echo ""

# 提供修复建议
echo "💡 修复建议:"
echo "1. 如果容器未运行: docker-compose up -d backend"
echo "2. 如果容器不断重启: 查看日志找出错误原因"
echo "3. 如果端口未映射: 检查 docker-compose.yml 配置"
echo "4. 重新构建: docker-compose build backend --no-cache && docker-compose up -d backend"

