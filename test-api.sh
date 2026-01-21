#!/bin/bash

echo "🧪 测试后端 API 连接..."
echo "================================"

API_URL="http://localhost:8080"

# 测试健康检查
echo "1. 测试健康检查端点:"
curl -s "$API_URL/health" || echo "   ❌ 连接失败"
echo ""
echo ""

# 测试统计数据
echo "2. 测试统计数据端点:"
curl -s "$API_URL/api/stats" || echo "   ❌ 连接失败"
echo ""
echo ""

# 测试表单提交
echo "3. 测试表单提交端点:"
curl -X POST "$API_URL/api/submit" \
  -H "Content-Type: application/json" \
  -d '{"name":"测试用户","email":"test@example.com","message":"测试消息"}' \
  -s || echo "   ❌ 连接失败"
echo ""
echo ""

# 检查容器状态
echo "4. 后端容器状态:"
docker ps | grep docker-study-backend || echo "   ❌ 容器未运行"
echo ""

# 查看后端日志
echo "5. 后端最近日志:"
docker logs docker-study-backend --tail=10 2>&1 || echo "   ❌ 无法获取日志"
echo ""

