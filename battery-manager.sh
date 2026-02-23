#!/bin/bash

# ============================================================================
# macOS 电池管理脚本
# 支持 Apple Silicon Mac (M1/M2/M3/M4)
# 
# 功能:
# 1. 限制充电模式 - 限制电池充电到指定电量（默认80%）
# 2. 充满模式 - 让电池充到100%
# 3. 放电模式 - 纯放电到指定电量后自动恢复充电
#
# 依赖: battery CLI 工具 (https://github.com/actuallymentor/battery)
# 安装: curl -s https://raw.githubusercontent.com/actuallymentor/battery/main/setup.sh | bash
# ============================================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 默认配置
DEFAULT_LIMIT=80
DEFAULT_DISCHARGE_TARGET=80
CHECK_INTERVAL=60  # 放电模式下的检查间隔（秒）

# ============================================================================
# 工具函数
# ============================================================================

print_header() {
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║           macOS 电池管理工具 (Apple Silicon)                   ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

# 检查 battery 工具是否已安装
check_battery_installed() {
    if ! command -v battery &> /dev/null; then
        print_error "未找到 'battery' 命令行工具"
        echo ""
        print_info "请先安装 battery CLI:"
        echo -e "    ${CYAN}curl -s https://raw.githubusercontent.com/actuallymentor/battery/main/setup.sh | bash${NC}"
        echo ""
        print_info "或通过 Homebrew 安装:"
        echo -e "    ${CYAN}brew install battery${NC}"
        echo ""
        exit 1
    fi
}

# 获取当前电池电量
get_battery_level() {
    pmset -g batt | grep -Eo "\d+%" | cut -d% -f1
}

# 获取充电状态
get_charging_status() {
    pmset -g batt | grep -q "AC Power" && echo "connected" || echo "battery"
}

# 显示当前电池状态
show_battery_status() {
    echo ""
    print_info "当前电池状态:"
    echo "----------------------------------------"
    
    local level=$(get_battery_level)
    local power_source=$(get_charging_status)
    
    echo -e "  电量: ${GREEN}${level}%${NC}"
    
    if [ "$power_source" = "connected" ]; then
        echo -e "  电源: ${GREEN}已连接充电器${NC}"
    else
        echo -e "  电源: ${YELLOW}使用电池${NC}"
    fi
    
    # 显示 battery 工具的状态
    echo ""
    echo "  详细状态:"
    battery status 2>/dev/null | sed 's/^/    /'
    echo "----------------------------------------"
    echo ""
}

# ============================================================================
# 核心功能
# ============================================================================

# 模式1: 限制充电模式
mode_limit_charge() {
    local limit=${1:-$DEFAULT_LIMIT}
    
    # 验证输入
    if ! [[ "$limit" =~ ^[0-9]+$ ]] || [ "$limit" -lt 20 ] || [ "$limit" -gt 100 ]; then
        print_error "无效的电量限制值: $limit (必须在 20-100 之间)"
        exit 1
    fi
    
    print_info "设置充电限制为 ${limit}%"
    echo ""
    
    # 使用 battery maintain 命令
    battery maintain "$limit"
    
    if [ $? -eq 0 ]; then
        print_status "充电限制已设置为 ${limit}%"
        print_info "电池将保持在 ${limit}% 左右"
        print_info "此设置会在重启后保持有效"
    else
        print_error "设置充电限制失败"
        exit 1
    fi
    
    show_battery_status
}

# 模式2: 充满电池模式
mode_full_charge() {
    print_info "启用完全充电模式..."
    echo ""
    
    # 停止 maintain 模式，允许充到 100%
    battery maintain stop 2>/dev/null
    battery charging on
    
    if [ $? -eq 0 ]; then
        print_status "已启用完全充电模式"
        print_info "电池将充电至 100%"
        print_warning "建议充满后使用 'limit' 模式保护电池"
    else
        print_error "启用完全充电模式失败"
        exit 1
    fi
    
    show_battery_status
}

# 模式3: 放电模式
mode_discharge() {
    local target=${1:-$DEFAULT_DISCHARGE_TARGET}
    
    # 验证输入
    if ! [[ "$target" =~ ^[0-9]+$ ]] || [ "$target" -lt 20 ] || [ "$target" -gt 95 ]; then
        print_error "无效的目标电量值: $target (必须在 20-95 之间)"
        exit 1
    fi
    
    local current_level=$(get_battery_level)
    
    if [ "$current_level" -le "$target" ]; then
        print_warning "当前电量 (${current_level}%) 已经低于或等于目标电量 (${target}%)"
        print_info "自动切换到充电限制模式..."
        mode_limit_charge "$target"
        return
    fi
    
    print_info "启动放电模式"
    print_info "目标电量: ${target}%"
    print_info "当前电量: ${current_level}%"
    echo ""
    
    # 使用 battery discharge 命令
    # 这会阻止充电器供电直到电量降到目标值
    print_info "开始放电... (按 Ctrl+C 取消)"
    echo ""
    
    # battery discharge 会自动处理放电逻辑
    battery discharge "$target"
    
    local exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        print_status "放电完成！已达到目标电量 ${target}%"
        echo ""
        print_info "自动切换到充电限制模式 (${target}%)..."
        battery maintain "$target"
        print_status "已设置充电限制为 ${target}%"
    elif [ $exit_code -eq 130 ]; then
        # 用户按了 Ctrl+C
        echo ""
        print_warning "放电已被用户取消"
        print_info "恢复正常充电..."
        battery charging on
    else
        print_error "放电过程出错"
        battery charging on
    fi
    
    show_battery_status
}

# 停止所有电池管理
mode_stop() {
    print_info "停止所有电池管理..."
    echo ""
    
    battery maintain stop 2>/dev/null
    battery charging on
    
    print_status "已停止电池管理，恢复正常充电行为"
    show_battery_status
}

# 显示帮助信息
show_help() {
    print_header
    echo "用法: $0 <命令> [参数]"
    echo ""
    echo "命令:"
    echo -e "  ${GREEN}limit${NC} [百分比]    限制充电模式 (默认: ${DEFAULT_LIMIT}%)"
    echo "                     将电池保持在指定电量"
    echo ""
    echo -e "  ${GREEN}full${NC}              充满模式"
    echo "                     允许电池充电至 100%"
    echo ""
    echo -e "  ${GREEN}discharge${NC} [百分比] 放电模式 (默认目标: ${DEFAULT_DISCHARGE_TARGET}%)"
    echo "                     放电到指定电量后自动切换到限制充电模式"
    echo ""
    echo -e "  ${GREEN}status${NC}            显示当前电池状态"
    echo ""
    echo -e "  ${GREEN}stop${NC}              停止所有电池管理，恢复默认充电行为"
    echo ""
    echo -e "  ${GREEN}help${NC}              显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 limit           # 限制充电到 80%"
    echo "  $0 limit 75        # 限制充电到 75%"
    echo "  $0 full            # 充满电池"
    echo "  $0 discharge       # 放电到 80% 后自动切换"
    echo "  $0 discharge 70    # 放电到 70% 后自动切换"
    echo "  $0 status          # 查看当前状态"
    echo "  $0 stop            # 停止电池管理"
    echo ""
    echo "依赖:"
    echo "  需要安装 battery CLI 工具"
    echo "  安装命令: curl -s https://raw.githubusercontent.com/actuallymentor/battery/main/setup.sh | bash"
    echo ""
}

# ============================================================================
# 主程序
# ============================================================================

main() {
    # 检查是否为 macOS
    if [[ "$(uname)" != "Darwin" ]]; then
        print_error "此脚本仅支持 macOS"
        exit 1
    fi
    
    # 检查依赖
    check_battery_installed
    
    local command=${1:-help}
    local param=$2
    
    case "$command" in
        limit|l|maintain|m)
            mode_limit_charge "$param"
            ;;
        full|f|charge|c)
            mode_full_charge
            ;;
        discharge|d|drain)
            mode_discharge "$param"
            ;;
        status|s)
            print_header
            show_battery_status
            ;;
        stop|off|reset)
            mode_stop
            ;;
        help|h|--help|-h)
            show_help
            ;;
        *)
            print_error "未知命令: $command"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 运行主程序
main "$@"
