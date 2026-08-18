#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BMC_DIR="/root/upgrade_bmc_v4"
SERVICE_NAME="upgrade-firmware.service"

is_interactive() {
    tty -s 2>/dev/null
}

read_ans() {
    if is_interactive; then
        read -r ans </dev/tty
    else
        ans=""
    fi
}

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

check_root() {
    if [ "$(id -u)" -ne 0 ]; then
        log_error "请以 root 身份运行此脚本"
        exit 1
    fi
}

install_pkg() {
    local pkg=$1
    if command -v apt-get &>/dev/null; then
        apt-get update -qq && apt-get install -y -qq "$pkg"
    elif command -v yum &>/dev/null; then
        yum install -y -q "$pkg"
    elif command -v dnf &>/dev/null; then
        dnf install -y -q "$pkg"
    else
        return 1
    fi
}

check_deps() {
    for cmd in gcc systemctl; do
        if ! command -v "$cmd" &>/dev/null; then
            log_error "缺少依赖: $cmd，请手动安装"
            exit 1
        fi
    done

    for tool in sshpass telnet; do
        if ! command -v "$tool" &>/dev/null; then
            log_warn "未安装 $tool，尝试自动安装 ..."
            if install_pkg "$tool"; then
                log_info "$tool 安装成功"
            else
                log_error "自动安装 $tool 失败，请手动安装: apt-get install $tool"
                exit 1
            fi
        fi
    done
}

install_files() {
    log_info "部署程序文件到 $BMC_DIR ..."

    if [ "$SCRIPT_DIR" = "$BMC_DIR" ]; then
        log_info "  已在目标目录中，跳过复制步骤"
        return 0
    fi

    if [ ! -d "$BMC_DIR" ]; then
        mkdir -p "$BMC_DIR"
    fi

    for f in upgrade_firmware upgrade_config.txt monitor_upgrade.sh upgrade-firmware.service SSL.p12 image.hpm; do
        src="$SCRIPT_DIR/$f"
        if [ -f "$src" ]; then
            cp "$src" "$BMC_DIR/$f"
            log_info "  已复制: $f"
        else
            log_warn "  未找到: $src (跳过)"
        fi
    done
}

compile() {
    log_info "编译程序 ..."
    if [ -f "$BMC_DIR/upgrade_firmware.c" ]; then
        gcc -Wall -o "$BMC_DIR/upgrade_firmware" "$BMC_DIR/upgrade_firmware.c" -lrt
        chmod +x "$BMC_DIR/upgrade_firmware"
        log_info "编译成功: $BMC_DIR/upgrade_firmware"
    else
        log_error "未找到源码文件 upgrade_firmware.c"
        exit 1
    fi
}

setup_permissions() {
    log_info "设置权限 ..."
    chmod +x "$BMC_DIR/upgrade_firmware" 2>/dev/null || true
    chmod +x "$BMC_DIR/monitor_upgrade.sh" 2>/dev/null || true
    chmod 644 "$BMC_DIR/upgrade_firmware.c" 2>/dev/null || true
    chmod 644 "$BMC_DIR/upgrade_config.txt" 2>/dev/null || true
    chmod 644 "$BMC_DIR/upgrade-firmware.service" 2>/dev/null || true
}

install_service() {
    log_info "安装 systemd 服务 ..."
    cp "$BMC_DIR/upgrade-firmware.service" "/etc/systemd/system/$SERVICE_NAME"
    systemctl daemon-reload
    systemctl enable "$SERVICE_NAME"
    log_info "服务已启用: $SERVICE_NAME"

    if command -v restorecon &>/dev/null; then
        restorecon -Rv "$BMC_DIR/" 2>/dev/null || true
        restorecon "/etc/systemd/system/$SERVICE_NAME" 2>/dev/null || true
        log_info "SELinux 上下文已重置"
    fi
}

start_service() {
    log_info "立即启动服务 (后台运行) ..."
    systemctl start "$SERVICE_NAME" &
    log_info "服务已启动，查看状态: systemctl status $SERVICE_NAME"
    log_info "查看日志: journalctl -u $SERVICE_NAME -f"
    log_info "查看升级日志: cat $BMC_DIR/upgrade_log.txt"
}

verify() {
    echo ""
    log_info "========== 安装验证 =========="
    echo "  程序:    $BMC_DIR/upgrade_firmware"
    echo "  配置:    $BMC_DIR/upgrade_config.txt"
    echo "  监控:    $BMC_DIR/monitor_upgrade.sh"
    echo "  服务:    /etc/systemd/system/$SERVICE_NAME"
    echo "  状态:    $(systemctl is-enabled "$SERVICE_NAME" 2>/dev/null || echo 'unknown')"
    echo "================================"
    echo ""
    log_info "一键启动命令: systemctl start $SERVICE_NAME"
}

cleanup_log() {
    if [ -f "$BMC_DIR/upgrade_log.txt" ]; then
        log_warn "检测到旧的升级日志文件，是否清除? [y/N]"
        read_ans
        if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
            rm -f "$BMC_DIR/upgrade_log.txt"
            log_info "已清除旧日志"
        fi
    fi
}

main() {
    echo "=========================================="
    echo "   BMC 固件升级服务 - 一键安装脚本"
    echo "=========================================="
    echo ""

    check_root
    check_deps
    install_files
    #compile
    setup_permissions
    install_service
    cleanup_log

    echo ""
    log_info "是否立即启动服务? [Y/n]"
    read_ans
    if [ "$ans" != "n" ] && [ "$ans" != "N" ]; then
        start_service
    else
        log_info "可稍后手动启动: systemctl start $SERVICE_NAME"
    fi

    verify
}

main
