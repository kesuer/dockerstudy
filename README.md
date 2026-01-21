# Docker 学习项目

这是一个使用 Docker 部署的全栈项目，前端使用 React，后端使用 Golang。

## 项目结构

```
DockerStudy/
├── frontend/          # React 前端应用
├── backend/           # Golang 后端服务
├── docker-compose.yml # Docker Compose 配置
└── README.md          # 项目说明文档
```

## 功能特性

- ✅ 前端表单提交数据到后端
- ✅ 定时轮询显示活跃用户数（每5秒自动刷新）
- ✅ 支持 Mac 本地 Docker 部署
- ✅ 支持腾讯云服务器 Docker 部署

## 快速开始

### 前置要求

- Docker Desktop (Mac) 或 Docker Engine (Linux)
- Docker Compose

### 本地部署（Mac）

1. 克隆项目到本地
2. 在项目根目录执行：
```bash
docker-compose up -d
```

3. 访问应用：
   - 前端：http://localhost:3000
   - 后端 API：http://localhost:8080

### 腾讯云服务器部署

#### 1. 准备工作

- 确保服务器已安装 Docker 和 Docker Compose
- 如果未安装，执行以下命令：

```bash
# 安装 Docker
curl -fsSL https://get.docker.com | bash

# 安装 Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

#### 2. 上传项目

将项目文件上传到服务器，可以使用以下方式：

```bash
# 方式1: 使用 scp
scp -r DockerStudy root@服务器IP:/root/

# 方式2: 使用 git
git clone <your-repo-url>
```

#### 3. 配置防火墙

在腾讯云控制台配置安全组，开放以下端口：
- **3000** (前端 HTTP)
- **8080** (后端 API 和 WebSocket)

或者使用命令行：

```bash
# 如果使用 ufw
sudo ufw allow 3000/tcp
sudo ufw allow 8080/tcp

# 如果使用 firewalld
sudo firewall-cmd --permanent --add-port=3000/tcp
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --reload
```

#### 4. 修改配置（可选）

如果需要修改前端连接的后端地址，编辑 `docker-compose.yml`：

```yaml
frontend:
  build:
    args:
      - VITE_API_URL=http://你的服务器IP:8080
      - VITE_WS_URL=ws://你的服务器IP:8080
```

#### 5. 启动服务

```bash
cd DockerStudy
docker-compose up -d
```

#### 6. 查看日志

```bash
# 查看所有服务日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f backend
docker-compose logs -f frontend
```

#### 7. 访问应用

- 前端：http://你的服务器IP:3000
- 后端 API：http://你的服务器IP:8080/api/stats
- 健康检查：http://你的服务器IP:8080/health

#### 8. 常见问题

**问题1：无法访问前端页面**
- 检查防火墙是否开放 3000 端口
- 检查容器是否正常运行：`docker-compose ps`
- 查看前端日志：`docker-compose logs frontend`

**问题2：WebSocket 连接失败**
- 确保前端配置的 WebSocket URL 正确
- 检查后端日志：`docker-compose logs backend`
- 确认 8080 端口已开放

**问题3：构建失败**
- 检查网络连接（需要下载依赖）
- 查看构建日志：`docker-compose build --no-cache`

### 停止服务

```bash
# 停止并删除容器
docker-compose down

# 停止并删除容器、网络、卷
docker-compose down -v
```

### 重新构建

```bash
# 重新构建并启动
docker-compose up -d --build

# 强制重新构建（不使用缓存）
docker-compose build --no-cache
docker-compose up -d
```

## 开发说明

### 后端开发

后端服务监听 8080 端口，提供以下接口：
- `POST /api/submit` - 提交表单数据
- `GET /api/stats` - 获取统计数据（活跃用户数、总提交数）

### 前端开发

前端应用运行在 3000 端口，包含：
- 表单提交功能
- 定时轮询显示活跃人数（每5秒自动刷新）

## 技术栈

- **前端**: React 18, Vite, 定时轮询
- **后端**: Golang 1.21+, Gorilla Mux
- **容器化**: Docker, Docker Compose

