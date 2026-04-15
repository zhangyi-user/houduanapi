$ErrorActionPreference = "Stop"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  图书借阅管理系统 Docker 自动化部署脚本" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$IMAGE_NAME = "book-manager"
$CONTAINER_NAME = "book-manager-container"
$PORT = 8080

Write-Host ""
Write-Host "[1/8] 检查环境..." -ForegroundColor Yellow
try {
    docker --version | Out-Null
    Write-Host "✓ Docker 环境检查通过" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker 未安装或未启动，请先安装并启动 Docker Desktop" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[2/8] 创建部署目录..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path "logs", "data" | Out-Null
Write-Host "✓ 目录结构创建完成" -ForegroundColor Green

Write-Host ""
Write-Host "[3/8] 停止并清理旧容器..." -ForegroundColor Yellow
docker stop $CONTAINER_NAME 2>$null
docker rm $CONTAINER_NAME 2>$null
Write-Host "✓ 旧容器已清理" -ForegroundColor Green

Write-Host ""
Write-Host "[4/8] 删除旧镜像..." -ForegroundColor Yellow
docker rmi "$IMAGE_NAME`:latest" 2>$null
Write-Host "✓ 旧镜像已清理" -ForegroundColor Green

Write-Host ""
Write-Host "[5/8] 清理端口占用..." -ForegroundColor Yellow
$portProcess = Get-NetTCPConnection -LocalPort $PORT -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
if ($portProcess) {
    Stop-Process -Id $portProcess -Force -ErrorAction SilentlyContinue
}
Write-Host "✓ 端口已清理" -ForegroundColor Green

Write-Host ""
Write-Host "[6/8] 构建新镜像..." -ForegroundColor Yellow
docker build -t "$IMAGE_NAME`:latest" .
Write-Host "✓ 镜像构建完成" -ForegroundColor Green

Write-Host ""
Write-Host "[7/8] 启动容器..." -ForegroundColor Yellow
docker run -d `
    --name $CONTAINER_NAME `
    --restart=always `
    -p "${PORT}:${PORT}" `
    -e TZ=Asia/Shanghai `
    -e JAVA_OPTS="-Xms512m -Xmx1024m -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -Djava.security.egd=file:/dev/./urandom" `
    -v "${PWD}/logs:/app/logs" `
    -v "${PWD}/data:/app/data" `
    "$IMAGE_NAME`:latest"
Write-Host "✓ 容器启动完成" -ForegroundColor Green

Write-Host ""
Write-Host "[8/8] 校验部署状态..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "           部署结果校验" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host ""
Write-Host "▶ 容器状态:" -ForegroundColor Yellow
docker ps --filter "name=$CONTAINER_NAME" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

Write-Host ""
Write-Host "▶ 镜像信息:" -ForegroundColor Yellow
docker images "$IMAGE_NAME`:latest" --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}\t{{.CreatedAt}}"

Write-Host ""
Write-Host "▶ 启动日志:" -ForegroundColor Yellow
docker logs --tail=30 $CONTAINER_NAME

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "           部署完成！" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "📌 服务访问地址: http://localhost:$PORT" -ForegroundColor Cyan
Write-Host "📌 容器名称: $CONTAINER_NAME" -ForegroundColor Cyan
Write-Host "📌 镜像名称: $IMAGE_NAME`:latest" -ForegroundColor Cyan
Write-Host ""
Write-Host "🔧 常用命令:" -ForegroundColor Yellow
Write-Host "   查看实时日志: docker logs -f $CONTAINER_NAME"
Write-Host "   重启服务:     docker restart $CONTAINER_NAME"
Write-Host "   停止服务:     docker stop $CONTAINER_NAME"
Write-Host "   进入容器:     docker exec -it $CONTAINER_NAME bash"
Write-Host ""
