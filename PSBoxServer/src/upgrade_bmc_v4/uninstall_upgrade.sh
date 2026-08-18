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

confirm() {
    echo ""
    log_warn "即将卸载 BMC 固件升级服务及所有相关文件"
    log_warn "  目标目录: $BMC_DIR"
    log_warn "  服务文件: /etc/systemd/system/$SERVICE_NAME"
    echo ""
    echo -n "确认卸载? [y/N] "
    read_ans
    if [ "$ans" != "y" ] && [ "$ans" != "Y" ]; then
        log_info "已取消卸载"
        exit 0
    fi
}

confirm_purge_logs() {
    echo ""
    echo -n "是否同时清除升级日志? [y/N] "
    read_ans
    if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
        return 0
    fi
    return 1
}

stop_service() {
    log_info "停止服务 ..."
    if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
        systemctl stop "$SERVICE_NAME"
        log_info "服务已停止"
    else
        log_info "服务未运行，跳过"
    fi
}

disable_service() {
    log_info "禁用服务 ..."
    if systemctl is-enabled --quiet "$SERVICE_NAME" 2>/dev/null; then
        systemctl disable "$SERVICE_NAME"
        log_info "服务已禁用"
    else
        log_info "服务未启用，跳过"
    fi
}

remove_service_file() {
    log_info "删除服务文件 ..."
    if [ -f "/etc/systemd/system/$SERVICE_NAME" ]; then
        rm -f "/etc/systemd/system/$SERVICE_NAME"
        systemctl daemon-reload
        log_info "服务文件已删除"
    else
        log_info "服务文件不存在，跳过"
    fi
}

remove_bmc_dir() {
    local purge_logs=$1
    log_info "删除程序文件 ..."
    if [ -d "$BMC_DIR" ]; then
        if [ $purge_logs -eq 1 ]; then
            rm -rf "$BMC_DIR"
            log_info "目录已删除: $BMC_DIR"
        else
            # 保留日志和镜像文件，删除其他程序文件
            #for f in upgrade_firmware upgrade_firmware.c upgrade_config.txt monitor_upgrade.sh upgrade-firmware.service .upgrade_success; do
            for f in upgrade_firmware upgrade_config.txt monitor_upgrade.sh upgrade-firmware.service; do
                if [ -f "$BMC_DIR/$f" ]; then
                    rm -f "$BMC_DIR/$f"
                    log_info "  已删除: $f"
                fi
            done
            log_info "程序文件已删除 (保留日志和镜像文件)"
            log_info "如需完全清理，手动执行: rm -rf $BMC_DIR"
        fi
    else
        log_info "目录不存在: $BMC_DIR"
    fi
}

main() {
    echo "=========================================="
    echo "   BMC 固件升级服务 - 一键卸载脚本"
    echo "=========================================="
    echo ""

    check_root
    confirm

    local purge_logs=0
    if confirm_purge_logs; then
        purge_logs=1
    fi

    echo ""
    stop_service
    disable_service
    remove_service_file
    remove_bmc_dir $purge_logs

    echo ""
    log_info "========== 卸载完成 =========="
    if [ $purge_logs -eq 1 ]; then
        log_info "所有文件已清除"
    else
        log_info "程序文件已删除"
        log_warn "日志文件保留在: $BMC_DIR/"
        log_warn "镜像文件保留在: $BMC_DIR/image.hpm (如存在)"
    fi
    echo "================================"
}

main
