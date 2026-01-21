# 故障排查指南

## 问题 1: docker-credential-desktop 找不到

**错误信息：**
```
error listing credentials - err: exec: "docker-credential-desktop": executable file not found in $PATH
```

**原因：** Docker 配置文件中指定了使用 Docker Desktop 的 credential helper，但你现在使用的是 Colima。

**解决方法：**

1. 检查 Docker 配置文件：
```bash
cat ~/.docker/config.json
```

2. 如果存在 `credsStore` 或 `credHelpers` 字段指向 `desktop`，需要修改或删除：

```bash
# 备份原配置
cp ~/.docker/config.json ~/.docker/config.json.bak

# 编辑配置文件，移除或注释掉 credsStore/credHelpers
nano ~/.docker/config.json
```

或者直接删除 credential helper 配置：
```bash
# 如果配置文件只有 credential helper，可以直接删除
rm ~/.docker/config.json
```

3. 重新尝试构建：
```bash
docker-compose up -d --build
```

## 问题 2: Docker Compose requires buildx plugin

**错误信息：**
```
WARN[0000] Docker Compose requires buildx plugin to be installed
```

**解决方法：**

1. 安装 buildx（如果使用 Colima，通常已包含）：
```bash
# 检查是否已安装
docker buildx version

# 如果没有，安装 buildx
mkdir -p ~/.docker/cli-plugins
curl -L "https://github.com/docker/buildx/releases/latest/download/buildx-v$(curl -s https://api.github.com/repos/docker/buildx/releases/latest | grep -oP '"tag_name": "\K[^"]*' | sed 's/v//').darwin-amd64" -o ~/.docker/cli-plugins/docker-buildx
chmod +x ~/.docker/cli-plugins/docker-buildx
```

2. 或者使用 Colima 自带的 buildx：
```bash
# 确保 Colima 已启动
colima start

# 验证 buildx
docker buildx version
```

## 问题 3: Docker 命令不可用

**解决方法：**

1. 确保 Colima 已启动：
```bash
colima start
```

2. 检查 Docker 环境：
```bash
# 检查 Colima 状态
colima status

# 检查 Docker 是否可用
docker version
```

3. 如果还是不可用，检查 PATH：
```bash
# 查看 PATH
echo $PATH

# 确保 Homebrew 的路径已添加（Apple Silicon）
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"

# 或者（Intel）
echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/usr/local/bin/brew shellenv)"
```

## 完整修复步骤

按顺序执行以下命令：

```bash
# 1. 启动 Colima
colima start

# 2. 修复 credential helper 问题
# 如果 ~/.docker/config.json 存在且包含 credsStore，编辑它
if [ -f ~/.docker/config.json ]; then
    # 备份
    cp ~/.docker/config.json ~/.docker/config.json.bak
    # 移除 credsStore（使用 sed 或手动编辑）
    cat ~/.docker/config.json | grep -v "credsStore" | grep -v "credHelpers" > ~/.docker/config.json.tmp
    mv ~/.docker/config.json.tmp ~/.docker/config.json
fi

# 3. 验证 Docker
docker version
docker buildx version

# 4. 重新构建项目
cd /Users/chrisduan/work/codeproject/DockerStudy
docker-compose up -d --build
```

