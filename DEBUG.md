# 调试指南 - 表单提交失败

## 问题现象
前端页面可以访问，但表单提交时显示"❌ 提交失败，请稍后重试"

## 排查步骤

### 1. 检查后端服务是否运行

```bash
# 检查容器状态
docker ps | grep docker-study-backend

# 查看后端日志
docker logs docker-study-frontend --tail=50
docker logs docker-study-backend --tail=50
```

### 2. 测试后端 API 连接

```bash
# 运行测试脚本
./test-api.sh

# 或手动测试
curl http://localhost:8080/health
curl http://localhost:8080/api/stats
curl -X POST http://localhost:8080/api/submit \
  -H "Content-Type: application/json" \
  -d '{"name":"测试","email":"test@example.com","message":"测试消息"}'
```

### 3. 检查浏览器控制台

1. 打开浏览器开发者工具 (F12)
2. 切换到 **Console** 标签
3. 尝试提交表单
4. 查看控制台输出的错误信息

应该能看到：
- `提交表单到: http://localhost:8080/api/submit`
- `提交数据: {...}`
- `响应状态: ...`
- 如果有错误，会显示详细的错误信息

### 4. 检查网络请求

1. 打开浏览器开发者工具 (F12)
2. 切换到 **Network** 标签
3. 尝试提交表单
4. 查看 `/api/submit` 请求：
   - 请求状态码
   - 请求 URL 是否正确
   - 响应内容

### 5. 常见问题及解决方案

#### 问题 A: 后端容器未运行

**症状：** `docker ps` 看不到 `docker-study-backend`

**解决：**
```bash
docker-compose up -d backend
```

#### 问题 B: 后端服务启动失败

**症状：** 容器存在但不断重启，或日志显示错误

**解决：**
```bash
# 查看详细日志
docker logs docker-study-backend

# 重新构建
docker-compose build backend --no-cache
docker-compose up -d backend
```

#### 问题 C: 端口冲突

**症状：** 8080 端口被占用

**解决：**
```bash
# 检查端口占用
lsof -i :8080

# 停止占用端口的进程，或修改 docker-compose.yml 中的端口映射
```

#### 问题 D: CORS 问题

**症状：** 浏览器控制台显示 CORS 错误

**解决：** 检查后端 `main.go` 中的 CORS 配置是否正确

#### 问题 E: 网络连接问题

**症状：** 请求超时或连接被拒绝

**解决：**
```bash
# 检查 Docker 网络
docker network ls
docker network inspect dockerstudy_app-network

# 确保前端和后端在同一网络中
docker-compose ps
```

### 6. 重新构建和启动

如果以上都不行，尝试完全重建：

```bash
# 停止所有服务
docker-compose down

# 清理构建缓存
docker system prune -f

# 重新构建并启动
docker-compose up -d --build

# 查看日志
docker-compose logs -f
```

### 7. 检查前端构建配置

前端在构建时，API URL 被硬编码。如果修改了配置，需要重新构建：

```bash
# 修改 docker-compose.yml 中的 VITE_API_URL 后
docker-compose build frontend --no-cache
docker-compose up -d frontend
```

## 快速诊断命令

```bash
# 一键检查所有状态
echo "=== 容器状态 ==="
docker-compose ps

echo ""
echo "=== 后端健康检查 ==="
curl -s http://localhost:8080/health || echo "后端不可访问"

echo ""
echo "=== 后端日志（最后10行）==="
docker logs docker-study-backend --tail=10 2>&1

echo ""
echo "=== 前端日志（最后10行）==="
docker logs docker-study-frontend --tail=10 2>&1
```

