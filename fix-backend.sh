#!/bin/bash

echo "🔧 修复后端服务..."
echo "================================"

# 停止现有容器
echo "1. 停止现有容器..."
docker-compose stop backend
docker-compose rm -f backend
echo ""

# 重新构建
echo "2. 重新构建后端..."
docker-compose build backend --no-cache
echo ""

# 启动服务
echo "3. 启动后端服务..."
docker-compose up -d backend
echo ""

# 等待服务启动
echo "4. 等待服务启动（5秒）..."
sleep 5
echo ""

# 检查容器状态
echo "5. 检查容器状态:"
docker ps | grep docker-study-backend || echo "   ❌ 容器未运行"
echo ""

# 查看日志
echo "6. 查看启动日志:"
docker logs docker-study-backend --tail=20
echo ""

# 测试连接
echo "7. 测试 API 连接:"
echo "   健康检查:"
curl -s -m 5 http://localhost:8080/health || echo "   ❌ 连接失败"
echo ""
echo "   统计数据:"
curl -s -m 5 http://localhost:8080/api/stats || echo "   ❌ 连接失败"
echo ""

echo "✅ 修复完成！"
echo ""
echo "如果仍然无法连接，请查看日志:"
echo "  docker logs docker-study-backend -f"

