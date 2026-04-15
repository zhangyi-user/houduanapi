#!/bin/bash

set -e

echo "=========================================="
echo "  图书借阅管理系统 Docker 自动化部署脚本"
echo "=========================================="

PROJECT_DIR=$(pwd)
JAR_FILE="target/book-manager.jar"
IMAGE_NAME="book-manager"
CONTAINER_NAME="book-manager-container"
PORT=8080

echo ""
echo "[1/8] 检查环境..."
command -v docker >/dev/null 2>&1 || { echo >&2 "Docker 未安装，请先安装 Docker"; exit 1; }
command -v mvn >/dev/null 2>&1 || { echo >&2 "Maven 未安装，请先安装 Maven"; exit 1; }
echo "✓ Docker 环境检查通过"
echo "✓ Maven 环境检查通过"

echo ""
echo "[2/8] 创建部署目录..."
mkdir -p logs data deploy
echo "✓ 目录结构创建完成"

echo ""
echo "[3/8] 执行 Maven 打包..."
mvn clean package -DskipTests -q
cp target/*.jar $JAR_FILE
echo "✓ Maven 打包完成"

echo ""
echo "[4/8] 停止并清理旧容器..."
docker stop $CONTAINER_NAME 2>/dev/null || true
docker rm $CONTAINER_NAME 2>/dev/null || true
echo "✓ 旧容器已清理"

echo ""
echo "[5/8] 删除旧镜像..."
docker rmi $IMAGE_NAME:latest 2>/dev/null || true
echo "✓ 旧镜像已清理"

echo ""
echo "[6/8] 清理端口占用..."
if command -v fuser >/dev/null 2>&1; then
    fuser -k $PORT/tcp 2>/dev/null || true
fi
echo "✓ 端口已清理"

echo ""
echo "[7/8] 构建新镜像并启动容器..."
docker build -t $IMAGE_NAME:latest .
docker run -d \
    --name $CONTAINER_NAME \
    --restart=always \
    -p $PORT:$PORT \
    -e TZ=Asia/Shanghai \
    -e JAVA_OPTS="-Xms512m -Xmx1024m -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -Djava.security.egd=file:/dev/./urandom" \
    -v $(pwd)/logs:/app/logs \
    -v $(pwd)/data:/app/data \
    $IMAGE_NAME:latest
echo "✓ 容器启动完成"

echo ""
echo "[8/8] 校验部署状态..."
sleep 10

echo ""
echo "=========================================="
echo "           部署结果校验"
echo "=========================================="

echo ""
echo "▶ 容器状态:"
docker ps --filter "name=$CONTAINER_NAME" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "▶ 容器日志:"
docker logs --tail=20 $CONTAINER_NAME

echo ""
echo "▶ 端口监听检测:"
if command -v netstat >/dev/null 2>&1; then
    netstat -tlnp | grep :$PORT || echo "端口检测中..."
fi

echo ""
echo "=========================================="
echo "           部署完成！"
echo "=========================================="
echo ""
echo "📌 服务访问地址: http://localhost:$PORT"
echo "📌 容器名称: $CONTAINER_NAME"
echo "📌 镜像名称: $IMAGE_NAME:latest"
echo ""
echo "🔧 常用命令:"
echo "   查看日志: docker logs -f $CONTAINER_NAME"
echo "   重启服务: docker restart $CONTAINER_NAME"
echo "   停止服务: docker stop $CONTAINER_NAME"
echo "   进入容器: docker exec -it $CONTAINER_NAME bash"
echo ""
