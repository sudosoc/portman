#!/usr/bin/env bash
# portman installer — auto-detects package manager and installs all dependencies

set -euo pipefail

INSTALL_DIR="/usr/local/bin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="$INSTALL_DIR/portman"
COMPLETION_DIR_BASH="/etc/bash_completion.d"
COMPLETION_DIR_ZSH="/usr/share/zsh/site-functions"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ─── Package maps per distro family ─────────────────────────────────────────
# Format: tool_name → "pkg_apt|pkg_dnf|pkg_pacman|pkg_zypper|pkg_apk"
declare -A PKG_MAP=(
    [lsof]="lsof|lsof|lsof|lsof|lsof"
    [ss]="iproute2|iproute|iproute2|iproute2|iproute2"
    [pstree]="psmisc|psmisc|psmisc|psmisc|psmisc"
    [notify-send]="libnotify-bin|libnotify|libnotify|libnotify-tools|libnotify"
    [jq]="jq|jq|jq|jq|jq"
)

REQUIRED_TOOLS=(lsof ss ps grep awk)
OPTIONAL_TOOLS=(pstree notify-send jq)

# ─── Detect package manager ──────────────────────────────────────────────────
detect_pkg_manager() {
    if   command -v apt-get  &>/dev/null; then echo "apt"
    elif command -v dnf      &>/dev/null; then echo "dnf"
    elif command -v yum      &>/dev/null; then echo "yum"
    elif command -v pacman   &>/dev/null; then echo "pacman"
    elif command -v zypper   &>/dev/null; then echo "zypper"
    elif command -v apk      &>/dev/null; then echo "apk"
    else echo "unknown"
    fi
}

# ─── Get package name for a given tool and pkg manager ──────────────────────
get_pkg_name() {
    local tool="$1"
    local mgr="$2"
    local entry="${PKG_MAP[$tool]:-}"
    [[ -z "$entry" ]] && { echo "$tool"; return; }

    case "$mgr" in
        apt)     echo "$entry" | cut -d'|' -f1 ;;
        dnf|yum) echo "$entry" | cut -d'|' -f2 ;;
        pacman)  echo "$entry" | cut -d'|' -f3 ;;
        zypper)  echo "$entry" | cut -d'|' -f4 ;;
        apk)     echo "$entry" | cut -d'|' -f5 ;;
        *)       echo "$tool" ;;
    esac
}

# ─── Install a package using detected manager ────────────────────────────────
install_pkg() {
    local pkg="$1"
    local mgr="$2"
    echo -e "  ${YELLOW}→ Installing '$pkg' via $mgr...${RESET}"
    case "$mgr" in
        apt)    apt-get install -y -qq "$pkg" ;;
        dnf)    dnf install -y -q "$pkg" ;;
        yum)    yum install -y -q "$pkg" ;;
        pacman) pacman -Sy --noconfirm --quiet "$pkg" ;;
        zypper) zypper install -y --quiet "$pkg" ;;
        apk)    apk add --quiet "$pkg" ;;
        *)
            echo -e "  ${RED}Unknown package manager — install '$pkg' manually.${RESET}"
            return 1
            ;;
    esac
}

# ─── Update package lists ────────────────────────────────────────────────────
update_pkg_lists() {
    local mgr="$1"
    echo -e "  ${CYAN}Updating package lists...${RESET}"
    case "$mgr" in
        apt)    apt-get update -qq ;;
        dnf)    dnf makecache -q ;;
        yum)    yum makecache -q ;;
        pacman) pacman -Sy --noconfirm --quiet ;;
        zypper) zypper refresh -q ;;
        apk)    apk update -q ;;
    esac
}

# ─── Install shell completion ────────────────────────────────────────────────
install_completion() {
    echo -e "\n${CYAN}Installing shell completions...${RESET}"

    # Bash completion
    if [[ -d "$COMPLETION_DIR_BASH" ]]; then
        "$TARGET" --completion bash > "$COMPLETION_DIR_BASH/portman" 2>/dev/null && \
            echo -e "  ${GREEN}✓ Bash completion installed${RESET}" || true
    fi

    # Zsh completion
    if [[ -d "$COMPLETION_DIR_ZSH" ]]; then
        "$TARGET" --completion zsh > "$COMPLETION_DIR_ZSH/_portman" 2>/dev/null && \
            echo -e "  ${GREEN}✓ Zsh completion installed${RESET}" || true
    fi

    echo -e "  ${YELLOW}Reload your shell or run: source ~/.bashrc${RESET}"
}

# ─── Write default config ────────────────────────────────────────────────────
write_default_config() {
    local config_dir="$HOME/.config/portman"
    local config_file="$config_dir/portman.conf"
    mkdir -p "$config_dir"

    if [[ ! -f "$config_file" ]]; then
        cat > "$config_file" << 'EOF'
# portman configuration
# Lines starting with # are comments

# Default watch interval in seconds
WATCH_INTERVAL=2

# Number of history lines shown by default
HISTORY_LINES=20

# Dashboard refresh interval in seconds
DASHBOARD_INTERVAL=3

# Auto-confirm kill without interactive prompt (true/false)
AUTO_CONFIRM=false

# Show banner on startup (true/false)
SHOW_BANNER=true

# Default output format: table | json | csv
OUTPUT_FORMAT=table

# Critical processes — portman will refuse to kill these (space-separated)
CRITICAL_PROCS="sshd systemd init udev dbus-daemon NetworkManager systemd-resolved auditd rsyslogd"
EOF
        echo -e "  ${GREEN}✓ Default config written to $config_file${RESET}"
    else
        echo -e "  ${YELLOW}Config already exists at $config_file — skipped${RESET}"
    fi
}

# ═════════════════════════════════════════════════════════════════════════════
#  MAIN INSTALLER
# ═════════════════════════════════════════════════════════════════════════════

main() {
    echo -e "${BOLD}${CYAN}"
    echo "  ╔══════════════════════════════════════╗"
    echo "  ║      portman — Installer v1.0        ║"
    echo "  ╚══════════════════════════════════════╝"
    echo -e "${RESET}"

    # Must run as root for /usr/local/bin install
    if [[ $EUID -ne 0 ]]; then
        echo -e "${RED}Please run as root: sudo bash install.sh${RESET}"
        exit 1
    fi

    local mgr
    mgr=$(detect_pkg_manager)
    echo -e "Package manager detected: ${CYAN}${mgr}${RESET}\n"

    # ── Check & install required tools ────────────────────────────────────────
    local missing_required=()
    for tool in "${REQUIRED_TOOLS[@]}"; do
        command -v "$tool" &>/dev/null || missing_required+=("$tool")
    done

    if [[ ${#missing_required[@]} -gt 0 ]]; then
        echo -e "${YELLOW}Missing required tools: ${missing_required[*]}${RESET}"
        if [[ "$mgr" == "unknown" ]]; then
            echo -e "${RED}Cannot auto-install — unknown package manager.${RESET}"
            echo -e "Please install manually: ${missing_required[*]}"
            exit 1
        fi
        update_pkg_lists "$mgr"
        for tool in "${missing_required[@]}"; do
            local pkg
            pkg=$(get_pkg_name "$tool" "$mgr")
            install_pkg "$pkg" "$mgr" && \
                echo -e "  ${GREEN}✓ Installed: $tool${RESET}" || \
                echo -e "  ${RED}✗ Failed to install: $tool${RESET}"
        done
    else
        echo -e "${GREEN}✓ All required tools present${RESET}"
    fi

    # ── Check & install optional tools ────────────────────────────────────────
    echo ""
    local missing_optional=()
    for tool in "${OPTIONAL_TOOLS[@]}"; do
        command -v "$tool" &>/dev/null || missing_optional+=("$tool")
    done

    if [[ ${#missing_optional[@]} -gt 0 ]]; then
        echo -e "${YELLOW}Optional tools missing: ${missing_optional[*]}${RESET}"
        read -rp "  Install optional tools for full features? [Y/n]: " yn
        if [[ "${yn,,}" != "n" ]]; then
            [[ "$mgr" != "unknown" ]] && update_pkg_lists "$mgr" 2>/dev/null || true
            for tool in "${missing_optional[@]}"; do
                local pkg
                pkg=$(get_pkg_name "$tool" "$mgr")
                install_pkg "$pkg" "$mgr" && \
                    echo -e "  ${GREEN}✓ Installed: $tool${RESET}" || \
                    echo -e "  ${YELLOW}  Skipped: $tool (not critical)${RESET}"
            done
        fi
    else
        echo -e "${GREEN}✓ All optional tools present${RESET}"
    fi

    # ── Install script ─────────────────────────────────────────────────────────
    echo ""
    if [[ ! -f "$SCRIPT_DIR/portman" ]]; then
        echo -e "${RED}portman script not found in $SCRIPT_DIR${RESET}"
        exit 1
    fi

    cp "$SCRIPT_DIR/portman" "$TARGET"
    chmod +x "$TARGET"
    echo -e "${GREEN}✓ portman installed → $TARGET${RESET}"

    # ── Write default config for the installing user ───────────────────────────
    # If called via sudo, write config for the real user
    local real_home
    if [[ -n "${SUDO_USER:-}" ]]; then
        real_home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
        HOME="$real_home" write_default_config
    else
        write_default_config
    fi

    # ── Shell completion ───────────────────────────────────────────────────────
    install_completion

    echo ""
    echo -e "${BOLD}${GREEN}════ Installation complete! ════${RESET}"
    echo -e "Run ${CYAN}portman --help${RESET} to get started."
    echo ""
}

main "$@"
