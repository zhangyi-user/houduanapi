# 图书借阅管理系统 - Docker 容器化部署文件
# 基于 Spring Boot + Java 8

# 使用 OpenJDK 8 作为基础镜像
FROM openjdk:8-jdk-alpine

# 维护者信息
LABEL maintainer="Book Management System"
LABEL description="图书借阅管理系统 Docker 镜像"

# 设置工作目录
WORKDIR /app

# 设置时区为上海
ENV TZ=Asia/Shanghai
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# 设置 JVM 参数（可根据服务器配置调整）
ENV JAVA_OPTS="-Xms512m -Xmx1024m -XX:+UseG1GC -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=/app/logs/heapdump.hprof"

# 设置 Spring Boot 配置
ENV SPRING_PROFILES_ACTIVE=prod
ENV SERVER_PORT=8080

# 创建日志目录
RUN mkdir -p /app/logs

# 复制 JAR 包到容器中
COPY book-manager.jar app.jar

# 暴露应用端口
EXPOSE 8080

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=60s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://localhost:8080/actuator/health || exit 1

# 启动命令
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -Djava.security.egd=file:/dev/./urandom -jar /app/app.jar"]
