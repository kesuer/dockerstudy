# 部署指南

## Mac 本地部署

### 1. 安装 Docker Desktop

从 [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop) 下载并安装。

### 2. 启动项目

```bash
# 进入项目目录
cd DockerStudy

# 启动所有服务
docker-compose up -d

# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f
```

### 3. 访问应用

- 前端：http://localhost:3000
- 后端 API：http://localhost:8080/api/stats
- 健康检查：http://localhost:8080/health

### 4. 停止服务

```bash
docker-compose down
```

## 腾讯云服务器部署

### 步骤 1: 服务器准备

#### 1.1 连接到服务器

```bash
ssh root@你的服务器IP
```

#### 1.2 安装 Docker

```bash
# 更新系统包
yum update -y  # CentOS/RHEL
# 或
apt update && apt upgrade -y  # Ubuntu/Debian

# 安装 Docker
curl -fsSL https://get.docker.com | bash

# 启动 Docker 服务
systemctl start docker
systemctl enable docker

# 验证安装
docker --version
```

#### 1.3 安装 Docker Compose

```bash
# 下载最新版本
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose

# 添加执行权限
sudo chmod +x /usr/local/bin/docker-compose

# 验证安装
docker-compose --version
```

### 步骤 2: 上传项目

#### 方式 1: 使用 Git

```bash
# 安装 git（如果未安装）
yum install git -y  # CentOS/RHEL
# 或
apt install git -y  # Ubuntu/Debian

# 克隆项目
git clone <your-repo-url>
cd DockerStudy
```

#### 方式 2: 使用 SCP（从本地 Mac）

```bash
# 在本地 Mac 终端执行
scp -r /Users/chrisduan/work/codeproject/DockerStudy root@你的服务器IP:/root/
```

#### 方式 3: 使用压缩包

```bash
# 在本地压缩项目
cd /Users/chrisduan/work/codeproject
tar -czf DockerStudy.tar.gz DockerStudy

# 上传到服务器
scp DockerStudy.tar.gz root@你的服务器IP:/root/

# 在服务器上解压
ssh root@你的服务器IP
cd /root
tar -xzf DockerStudy.tar.gz
cd DockerStudy
```

### 步骤 3: 配置防火墙

#### 3.1 腾讯云安全组配置

1. 登录 [腾讯云控制台](https://console.cloud.tencent.com/)
2. 进入 **云服务器** -> **安全组**
3. 选择你的服务器对应的安全组
4. 点击 **入站规则** -> **添加规则**
5. 添加以下规则：
   - 端口：3000，协议：TCP，来源：0.0.0.0/0
   - 端口：8080，协议：TCP，来源：0.0.0.0/0

#### 3.2 服务器防火墙配置

**CentOS/RHEL (firewalld):**

```bash
# 开放端口
firewall-cmd --permanent --add-port=3000/tcp
firewall-cmd --permanent --add-port=8080/tcp
firewall-cmd --reload

# 查看已开放端口
firewall-cmd --list-ports
```

**Ubuntu/Debian (ufw):**

```bash
# 开放端口
ufw allow 3000/tcp
ufw allow 8080/tcp

# 启用防火墙（如果未启用）
ufw enable

# 查看状态
ufw status
```

### 步骤 4: 修改配置（重要）

编辑 `docker-compose.yml`，将前端的环境变量改为服务器 IP：

```yaml
frontend:
  build:
    context: ./frontend
    dockerfile: Dockerfile
    args:
      - VITE_API_URL=http://你的服务器IP:8080
      - VITE_WS_URL=ws://你的服务器IP:8080
```

或者使用环境变量文件：

```bash
# 创建 .env 文件
cat > .env << EOF
SERVER_IP=你的服务器IP
VITE_API_URL=http://你的服务器IP:8080
VITE_WS_URL=ws://你的服务器IP:8080
EOF
```

### 步骤 5: 启动服务

```bash
# 进入项目目录
cd /root/DockerStudy

# 构建并启动服务
docker-compose up -d --build

# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f
```

### 步骤 6: 验证部署

```bash
# 检查容器是否运行
docker ps

# 测试后端 API
curl http://localhost:8080/health

# 测试前端（在服务器上）
curl http://localhost:3000
```

### 步骤 7: 访问应用

在浏览器中访问：
- 前端：http://你的服务器IP:3000
- 后端 API：http://你的服务器IP:8080/api/stats

## 常用命令

### 查看日志

```bash
# 查看所有服务日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f backend
docker-compose logs -f frontend

# 查看最近 100 行日志
docker-compose logs --tail=100
```

### 重启服务

```bash
# 重启所有服务
docker-compose restart

# 重启特定服务
docker-compose restart backend
docker-compose restart frontend
```

### 更新代码

```bash
# 停止服务
docker-compose down

# 拉取最新代码（如果使用 Git）
git pull

# 重新构建并启动
docker-compose up -d --build
```

### 清理资源

```bash
# 停止并删除容器
docker-compose down

# 停止并删除容器、网络、卷
docker-compose down -v

# 删除未使用的镜像
docker image prune -a
```

## 故障排查

### 问题 1: 无法访问前端页面

**检查项：**
1. 确认容器正在运行：`docker-compose ps`
2. 检查防火墙是否开放 3000 端口
3. 查看前端日志：`docker-compose logs frontend`
4. 检查端口是否被占用：`netstat -tulpn | grep 3000`

### 问题 2: WebSocket 连接失败

**检查项：**
1. 确认后端服务正常运行：`docker-compose logs backend`
2. 检查前端配置的 WebSocket URL 是否正确
3. 确认 8080 端口已开放
4. 检查浏览器控制台的错误信息

### 问题 3: 构建失败

**检查项：**
1. 检查网络连接（需要下载依赖）
2. 查看详细构建日志：`docker-compose build --no-cache`
3. 检查 Docker 磁盘空间：`docker system df`
4. 清理构建缓存：`docker builder prune`

### 问题 4: 端口冲突

如果端口被占用，可以修改 `docker-compose.yml` 中的端口映射：

```yaml
ports:
  - "3001:3000"  # 将前端改为 3001 端口
  - "8081:8080"  # 将后端改为 8081 端口
```

记得同时更新防火墙和安全组配置。

## 性能优化

### 1. 使用多阶段构建（已实现）

项目已使用多阶段构建，减小镜像体积。

### 2. 使用 .dockerignore（已实现）

已配置 `.dockerignore` 文件，排除不必要的文件。

### 3. 生产环境建议

- 使用 Nginx 反向代理
- 配置 HTTPS
- 使用环境变量管理配置
- 配置日志轮转
- 设置资源限制

## 监控和维护

### 查看资源使用

```bash
# 查看容器资源使用
docker stats

# 查看系统资源
top
htop
```

### 备份数据

虽然当前项目没有持久化数据，但如果将来添加数据库，建议定期备份。

### 日志管理

```bash
# 限制日志大小（在 docker-compose.yml 中添加）
logging:
  driver: "json-file"
  options:
    max-size: "10m"
    max-file: "3"
```

