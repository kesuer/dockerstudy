# 快速修复指南

## ✅ 已修复的问题

1. **移除了 docker-compose.yml 中过时的 `version` 字段**
2. **修复了 Docker 配置文件**，移除了 `credsStore: "desktop"`

## 🔧 接下来需要做的

### 步骤 1: 确保 Colima 已安装并启动

```bash
# 如果还没有安装 Homebrew，先安装
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 安装后，根据提示执行这两行（Apple Silicon Mac）
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"

# 或者（Intel Mac）
echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/usr/local/bin/brew shellenv)"

# 安装 docker 和 colima
brew install docker docker-compose colima

# 启动 Colima
colima start

# 验证
docker version
docker buildx version
```

### 步骤 2: 重新构建项目

```bash
cd /Users/chrisduan/work/codeproject/DockerStudy
docker-compose up -d --build
```

## 📝 如果仍然遇到问题

### 问题 A: buildx 插件缺失

```bash
# 检查 buildx
docker buildx version

# 如果不存在，安装 buildx
mkdir -p ~/.docker/cli-plugins
curl -L "https://github.com/docker/buildx/releases/latest/download/buildx-v0.11.2.darwin-amd64" -o ~/.docker/cli-plugins/docker-buildx
chmod +x ~/.docker/cli-plugins/docker-buildx
```

### 问题 B: Docker 命令找不到

确保 Colima 已启动：
```bash
colima status
colima start
```

然后重新加载 shell 配置：
```bash
source ~/.zprofile
# 或者
source ~/.zshrc
```

### 问题 C: 仍然提示 credential-desktop 错误

如果还有这个错误，可以完全重置 Docker 配置：
```bash
# 备份并删除配置
mv ~/.docker/config.json ~/.docker/config.json.backup
mkdir -p ~/.docker
echo '{"auths":{},"currentContext":"colima"}' > ~/.docker/config.json
```

## ✅ 验证安装

执行以下命令，确保都能正常工作：

```bash
# 1. 检查 Docker
docker --version
docker info

# 2. 检查 Docker Compose
docker-compose --version

# 3. 检查 Colima
colima status

# 4. 测试运行容器
docker run hello-world
```

如果以上都成功，就可以运行项目了！

