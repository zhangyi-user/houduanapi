# =============================================================================
# 图书借阅管理系统 - Docker 容器化部署脚本 (PowerShell)
# 项目: Spring Boot + Java 8 + HTML
# =============================================================================

# 配置变量
$APP_NAME = "book-manager"
$JAR_NAME = "book-manager.jar"
$DOCKER_IMAGE_NAME = "book-management-system"
$DOCKER_IMAGE_TAG = "latest"
$CONTAINER_NAME = "book-manager-container"
$HOST_PORT = 8080
$CONTAINER_PORT = 8080
$DEPLOY_DIR = "C:\deploy\book-manager"
$LOG_DIR = "C:\deploy\book-manager\logs"

# 颜色函数
function Write-Info($message) {
    Write-Host "[INFO] $message" -ForegroundColor Cyan
}

function Write-Success($message) {
    Write-Host "[SUCCESS] $message" -ForegroundColor Green
}

function Write-Warn($message) {
    Write-Host "[WARN] $message" -ForegroundColor Yellow
}

function Write-Error($message) {
    Write-Host "[ERROR] $message" -ForegroundColor Red
}

# =============================================================================
# 步骤 1: 检测环境
# =============================================================================
function Check-Environment {
    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Blue
    Write-Host "  图书借阅管理系统 - Docker 部署脚本" -ForegroundColor Blue
    Write-Host "==========================================" -ForegroundColor Blue
    Write-Host ""
    Write-Info "步骤 1: 检测环境..."
    
    # 检查 Docker 是否安装
    try {
        $dockerVersion = docker --version
        Write-Success "Docker 已安装: $dockerVersion"
    }
    catch {
        Write-Error "Docker 未安装，请先安装 Docker"
        exit 1
    }
    
    # 检查 Docker 是否运行
    try {
        $null = docker info 2>$null
        Write-Success "Docker 服务运行正常"
    }
    catch {
        Write-Error "Docker 服务未运行，请启动 Docker 服务"
        exit 1
    }
    
    Write-Host ""
}

# =============================================================================
# 步骤 2: 创建部署目录
# =============================================================================
function Create-DeployDirectory {
    Write-Info "步骤 2: 创建部署目录..."
    
    if (!(Test-Path $DEPLOY_DIR)) {
        New-Item -ItemType Directory -Path $DEPLOY_DIR -Force | Out-Null
        Write-Success "创建部署目录: $DEPLOY_DIR"
    }
    else {
        Write-Warn "部署目录已存在: $DEPLOY_DIR"
    }
    
    if (!(Test-Path $LOG_DIR)) {
        New-Item -ItemType Directory -Path $LOG_DIR -Force | Out-Null
        Write-Success "创建日志目录: $LOG_DIR"
    }
    
    Write-Host ""
}

# =============================================================================
# 步骤 3: 清理旧容器
# =============================================================================
function Cleanup-OldContainer {
    Write-Info "步骤 3: 清理旧容器和镜像..."
    
    # 停止并删除旧容器
    $existingContainer = docker ps -a --format '{{.Names}}' | Select-String "^$CONTAINER_NAME$"
    if ($existingContainer) {
        Write-Warn "发现旧容器，正在停止..."
        docker stop $CONTAINER_NAME 2>$null | Out-Null
        docker rm $CONTAINER_NAME 2>$null | Out-Null
        Write-Success "旧容器已删除: $CONTAINER_NAME"
    }
    else {
        Write-Info "未发现旧容器"
    }
    
    # 删除旧镜像
    $oldImageId = docker images "$DOCKER_IMAGE_NAME`:$DOCKER_IMAGE_TAG" --format "{{.ID}}"
    if ($oldImageId) {
        Write-Warn "发现旧镜像，正在删除..."
        docker rmi $oldImageId 2>$null | Out-Null
        Write-Success "旧镜像已删除"
    }
    else {
        Write-Info "未发现旧镜像"
    }
    
    # 清理未使用的资源
    docker system prune -f 2>$null | Out-Null
    
    Write-Host ""
}

# =============================================================================
# 步骤 4: 检查端口
# =============================================================================
function Check-Port {
    Write-Info "步骤 4: 检查端口占用..."
    
    $portInUse = Get-NetTCPConnection -LocalPort $HOST_PORT -ErrorAction SilentlyContinue
    if ($portInUse) {
        Write-Warn "端口 $HOST_PORT 已被占用"
        Write-Info "占用进程 PID: $($portInUse.OwningProcess)"
    }
    else {
        Write-Success "端口 $HOST_PORT 可用"
    }
    
    Write-Host ""
}

# =============================================================================
# 步骤 5: 构建镜像
# =============================================================================
function Build-Image {
    Write-Info "步骤 5: 构建 Docker 镜像..."
    Write-Info "镜像名称: $DOCKER_IMAGE_NAME`:$DOCKER_IMAGE_TAG"
    
    Set-Location $DEPLOY_DIR
    
    # 复制 Dockerfile 到部署目录
    $sourceDockerfile = "c:\Users\Mayn\工作目录\houduanapi\Dockerfile"
    if (Test-Path $sourceDockerfile) {
        Copy-Item $sourceDockerfile "$DEPLOY_DIR\Dockerfile" -Force
    }
    
    # 构建镜像
    docker build -t "$DOCKER_IMAGE_NAME`:$DOCKER_IMAGE_TAG" .
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Docker 镜像构建成功"
    }
    else {
        Write-Error "Docker 镜像构建失败"
        exit 1
    }
    
    Write-Host ""
}

# =============================================================================
# 步骤 6: 启动容器
# =============================================================================
function Start-Container {
    Write-Info "步骤 6: 启动容器..."
    Write-Info "容器名称: $CONTAINER_NAME"
    Write-Info "端口映射: $HOST_PORT`:$CONTAINER_PORT"
    
    docker run -d `
        --name $CONTAINER_NAME `
        -p "${HOST_PORT}:$CONTAINER_PORT" `
        -v "${LOG_DIR}:/app/logs" `
        --restart=unless-stopped `
        -e TZ=Asia/Shanghai `
        -e JAVA_OPTS="-Xms512m -Xmx1024m -XX:+UseG1GC" `
        "$DOCKER_IMAGE_NAME`:$DOCKER_IMAGE_TAG"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "容器启动成功"
    }
    else {
        Write-Error "容器启动失败"
        exit 1
    }
    
    Write-Host ""
}

# =============================================================================
# 步骤 7: 检查容器状态
# =============================================================================
function Check-ContainerStatus {
    Write-Info "步骤 7: 检查容器运行状态..."
    
    Write-Info "等待容器启动 (5秒)..."
    Start-Sleep -Seconds 5
    
    $containerInfo = docker inspect $CONTAINER_NAME 2>$null | ConvertFrom-Json
    $containerStatus = $containerInfo.State.Status
    
    if ($containerStatus -eq "running") {
        Write-Success "容器运行状态: $containerStatus"
    }
    else {
        Write-Error "容器运行状态异常: $containerStatus"
        Write-Info "查看容器日志:"
        docker logs $CONTAINER_NAME
        exit 1
    }
    
    Write-Host ""
}

# =============================================================================
# 步骤 8: 输出部署信息
# =============================================================================
function Show-DeploymentInfo {
    Write-Host "==========================================" -ForegroundColor Green
    Write-Host "  部署完成 - 服务信息" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Green
    Write-Host ""
    
    $serverIP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike "127.*" } | Select-Object -First 1).IPAddress
    
    Write-Success "🚀 服务访问地址:"
    Write-Info "   - 本地访问: http://localhost:$HOST_PORT"
    Write-Info "   - 内网访问: http://$serverIP`:$HOST_PORT"
    Write-Host ""
    
    Write-Success "📦 容器信息:"
    $containerId = (docker inspect -f '{{.Id}}' $CONTAINER_NAME).Substring(0, 12)
    Write-Info "   - 容器名称: $CONTAINER_NAME"
    Write-Info "   - 容器 ID: $containerId"
    Write-Info "   - 镜像名称: $DOCKER_IMAGE_NAME`:$DOCKER_IMAGE_TAG"
    Write-Info "   - 端口映射: $HOST_PORT`:$CONTAINER_PORT"
    Write-Host ""
    
    Write-Success "📋 常用命令:"
    Write-Info "   - 查看日志: docker logs -f $CONTAINER_NAME"
    Write-Info "   - 进入容器: docker exec -it $CONTAINER_NAME sh"
    Write-Info "   - 停止容器: docker stop $CONTAINER_NAME"
    Write-Info "   - 重启容器: docker restart $CONTAINER_NAME"
    Write-Info "   - 查看状态: docker ps | findstr $CONTAINER_NAME"
    Write-Host ""
    
    Write-Success "📁 文件位置:"
    Write-Info "   - 部署目录: $DEPLOY_DIR"
    Write-Info "   - 日志目录: $LOG_DIR"
    Write-Host ""
    
    Write-Success "✅ 部署成功完成！"
    Write-Host "==========================================" -ForegroundColor Green
}

# =============================================================================
# 主函数
# =============================================================================
function Main {
    Check-Environment
    Create-DeployDirectory
    Cleanup-OldContainer
    Check-Port
    Build-Image
    Start-Container
    Check-ContainerStatus
    Show-DeploymentInfo
}

# 执行主函数
Main
