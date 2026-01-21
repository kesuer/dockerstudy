# 构建阶段
FROM golang:1.21-alpine AS builder

WORKDIR /app

# 先复制 go.mod（go.sum 由容器内生成）
COPY go.mod ./

# 再复制全部源码（包含 main.go 等）
COPY . .

# 在容器内整理依赖并生成 go.sum
RUN go mod tidy

# 构建应用
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o main .

# 运行阶段
FROM alpine:latest

RUN apk --no-cache add ca-certificates

WORKDIR /root/

# 从构建阶段复制二进制文件
COPY --from=builder /app/main .

EXPOSE 8080

CMD ["./main"]

