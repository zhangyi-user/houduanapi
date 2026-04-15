#!/bin/bash
# =============================================================================
# 图书借阅管理系统 - Docker 容器化部署脚本
# 项目: Spring Boot + Java 8 + HTML
# 作者: Auto-generated
# 日期: $(date +%Y-%m-%d)
# =============================================================================

# 配置变量
APP_NAME="book-manager"
JAR_NAME="book-manager.jar"
DOCKER_IMAGE_NAME="book-management-system"
DOCKER_IMAGE_TAG="latest"
CONTAINER_NAME="book-manager-container"
HOST_PORT=8080
CONTAINER_PORT=8080
DEPLOY_DIR="/opt/book-manager"
LOG_DIR="/opt/book-manager/logs"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的日志
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# =============================================================================
# 步骤 1: 检测环境
# =============================================================================
check_environment() {
    log_info "=========================================="
    log_info "  图书借阅管理系统 - Docker 部署脚本"
    log_info "=========================================="
    log_info ""
    log_info "步骤 1: 检测环境..."
    
    # 检查 Docker 是否安装
    if ! command -v docker &> /dev/null; then
        log_error "Docker 未安装，请先安装 Docker"
        exit 1
    fi
    
    # 检查 Docker 版本
    DOCKER_VERSION=$(docker --version)
    log_success "Docker 已安装: $DOCKER_VERSION"
    
    # 检查 Docker 是否运行
    if ! docker info &> /dev/null; then
        log_error "Docker 服务未运行，请启动 Docker 服务"
        exit 1
    fi
    log_success "Docker 服务运行正常"
    
    log_info ""
}

# =============================================================================
# 步骤 2: 创建部署目录
# =============================================================================
create_deploy_directory() {
    log_info "步骤 2: 创建部署目录..."
    
    if [ ! -d "$DEPLOY_DIR" ]; then
        mkdir -p "$DEPLOY_DIR"
        log_success "创建部署目录: $DEPLOY_DIR"
    else
        log_warn "部署目录已存在: $DEPLOY_DIR"
    fi
    
    if [ ! -d "$LOG_DIR" ]; then
        mkdir -p "$LOG_DIR"
        log_success "创建日志目录: $LOG_DIR"
    fi
    
    log_info ""
}

# =============================================================================
# 步骤 3: 停止并删除旧容器
# =============================================================================
cleanup_old_container() {
    log_info "步骤 3: 清理旧容器和镜像..."
    
    # 停止并删除旧容器
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        log_warn "发现旧容器，正在停止..."
        docker stop "$CONTAINER_NAME" &> /dev/null
        docker rm "$CONTAINER_NAME" &> /dev/null
        log_success "旧容器已删除: $CONTAINER_NAME"
    else
        log_info "未发现旧容器"
    fi
    
    # 删除旧镜像
    OLD_IMAGE_ID=$(docker images "$DOCKER_IMAGE_NAME:$DOCKER_IMAGE_TAG" --format "{{.ID}}")
    if [ -n "$OLD_IMAGE_ID" ]; then
        log_warn "发现旧镜像，正在删除..."
        docker rmi "$OLD_IMAGE_ID" &> /dev/null
        log_success "旧镜像已删除"
    else
        log_info "未发现旧镜像"
    fi
    
    # 清理未使用的镜像和容器（可选）
    docker system prune -f &> /dev/null
    
    log_info ""
}

# =============================================================================
# 步骤 4: 检查端口占用
# =============================================================================
check_port() {
    log_info "步骤 4: 检查端口占用..."
    
    # 检查端口是否被占用
    if lsof -Pi :"$HOST_PORT" -sTCP:LISTEN -t &> /dev/null || \
       netstat -tuln 2>/dev/null | grep -q ":$HOST_PORT "; then
        log_warn "端口 $HOST_PORT 已被占用"
        log_info "尝试释放端口..."
        
        # 查找占用端口的进程并杀死
        PID=$(lsof -ti:"$HOST_PORT" 2>/dev/null)
        if [ -n "$PID" ]; then
            kill -9 "$PID" 2>/dev/null
            log_success "已释放端口 $HOST_PORT"
        fi
    else
        log_success "端口 $HOST_PORT 可用"
    fi
    
    log_info ""
}

# =============================================================================
# 步骤 5: 构建 Docker 镜像
# =============================================================================
build_image() {
    log_info "步骤 5: 构建 Docker 镜像..."
    log_info "镜像名称: $DOCKER_IMAGE_NAME:$DOCKER_IMAGE_TAG"
    
    cd "$DEPLOY_DIR" || exit 1
    
    # 构建镜像
    if docker build -t "$DOCKER_IMAGE_NAME:$DOCKER_IMAGE_TAG" .; then
        log_success "Docker 镜像构建成功"
    else
        log_error "Docker 镜像构建失败"
        exit 1
    fi
    
    log_info ""
}

# =============================================================================
# 步骤 6: 启动容器
# =============================================================================
start_container() {
    log_info "步骤 6: 启动容器..."
    log_info "容器名称: $CONTAINER_NAME"
    log_info "端口映射: $HOST_PORT:$CONTAINER_PORT"
    
    # 启动容器
    docker run -d \
        --name "$CONTAINER_NAME" \
        -p "$HOST_PORT:$CONTAINER_PORT" \
        -v "$LOG_DIR:/app/logs" \
        --restart=unless-stopped \
        -e TZ=Asia/Shanghai \
        -e JAVA_OPTS="-Xms512m -Xmx1024m -XX:+UseG1GC" \
        "$DOCKER_IMAGE_NAME:$DOCKER_IMAGE_TAG"
    
    if [ $? -eq 0 ]; then
        log_success "容器启动成功"
    else
        log_error "容器启动失败"
        exit 1
    fi
    
    log_info ""
}

# =============================================================================
# 步骤 7: 检查容器状态
# =============================================================================
check_container_status() {
    log_info "步骤 7: 检查容器运行状态..."
    
    # 等待容器启动
    log_info "等待容器启动 (5秒)..."
    sleep 5
    
    # 检查容器状态
    CONTAINER_STATUS=$(docker inspect -f '{{.State.Status}}' "$CONTAINER_NAME" 2>/dev/null)
    
    if [ "$CONTAINER_STATUS" = "running" ]; then
        log_success "容器运行状态: $CONTAINER_STATUS"
    else
        log_error "容器运行状态异常: $CONTAINER_STATUS"
        log_info "查看容器日志:"
        docker logs "$CONTAINER_NAME"
        exit 1
    fi
    
    # 检查端口监听
    log_info "检查端口监听..."
    if docker exec "$CONTAINER_NAME" sh -c "netstat -tuln 2>/dev/null | grep ':$CONTAINER_PORT'" &> /dev/null || \
       docker exec "$CONTAINER_NAME" sh -c "ss -tuln 2>/dev/null | grep ':$CONTAINER_PORT'" &> /dev/null; then
        log_success "应用端口 $CONTAINER_PORT 监听正常"
    else
        log_warn "无法确认端口监听状态，容器可能还在启动中"
    fi
    
    log_info ""
}

# =============================================================================
# 步骤 8: 输出部署信息
# =============================================================================
show_deployment_info() {
    log_info "=========================================="
    log_info "  部署完成 - 服务信息"
    log_info "=========================================="
    log_info ""
    
    # 获取服务器 IP
    SERVER_IP=$(hostname -I | awk '{print $1}')
    
    log_success "🚀 服务访问地址:"
    log_info "   - 本地访问: http://localhost:$HOST_PORT"
    log_info "   - 内网访问: http://$SERVER_IP:$HOST_PORT"
    log_info ""
    
    log_success "📦 容器信息:"
    log_info "   - 容器名称: $CONTAINER_NAME"
    log_info "   - 容器 ID: $(docker inspect -f '{{.Id}}' "$CONTAINER_NAME" | cut -c1-12)"
    log_info "   - 镜像名称: $DOCKER_IMAGE_NAME:$DOCKER_IMAGE_TAG"
    log_info "   - 端口映射: $HOST_PORT:$CONTAINER_PORT"
    log_info ""
    
    log_success "📋 常用命令:"
    log_info "   - 查看日志: docker logs -f $CONTAINER_NAME"
    log_info "   - 进入容器: docker exec -it $CONTAINER_NAME sh"
    log_info "   - 停止容器: docker stop $CONTAINER_NAME"
    log_info "   - 重启容器: docker restart $CONTAINER_NAME"
    log_info "   - 查看状态: docker ps | grep $CONTAINER_NAME"
    log_info ""
    
    log_success "📁 文件位置:"
    log_info "   - 部署目录: $DEPLOY_DIR"
    log_info "   - 日志目录: $LOG_DIR"
    log_info ""
    
    # 显示容器资源使用情况
    log_info "💻 容器资源使用:"
    docker stats "$CONTAINER_NAME" --no-stream --format \
        "   - CPU: {{.CPUPerc}} | 内存: {{.MemUsage}} | 网络: {{.NetIO}} | 磁盘: {{.BlockIO}}" 2>/dev/null || \
        log_info "   (资源统计需要等待容器完全启动)"
    log_info ""
    
    log_success "✅ 部署成功完成！"
    log_info "=========================================="
}

# =============================================================================
# 主函数
# =============================================================================
main() {
    check_environment
    create_deploy_directory
    cleanup_old_container
    check_port
    build_image
    start_container
    check_container_status
    show_deployment_info
}

# 执行主函数
main
