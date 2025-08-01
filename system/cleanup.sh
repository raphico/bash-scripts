#!/usr/bin/env bash

# cleanup.sh frees up system resources

set -euo pipefail

DRY_RUN=false
LOG_FILE="${HOME}/.cleanup.log"
SCRIPT_NAME=$(basename "$0")
SUCCESS=false

# ------------------- Helpers -------------------
print_help() {
    echo "Usage: ${SCRIPT_NAME} [OPTIONS]"
    echo
    echo "Options:"
    echo "  --dry-run      Show what actions would be performed without making changes"
    echo "  --help         Display this help message and exit"
    echo
    echo "Example:"
    echo "  ${SCRIPT_NAME} --dry-run"
}

timestamp() {
    date "+%Y-%m-%d %H:%M:%S"
}

log() {
    echo "$1" | tee -a "$LOG_FILE"
}

header() {
    log ""
    log "========== $1 =========="
}

prompt() {
    local message=$1
    while true; do
        read -rp "$message (y/n): " confirm
        case "$confirm" in
            [Yy]|[Yy][Ee][Ss]) 
                return 0 
                ;;
            [Nn]|[Nn][Oo]) 
                return 1 
                ;;
            *) 
                echo "Invalid input. Please enter yes or no." 
                ;;
        esac
    done
}

# ------------------- Error handling -------------------
cleanup() {
    if $SUCCESS; then
        log "✅ Cleanup completed successfully at: $(timestamp)"
    else
        log "❌ Cleanup ended with errors at: $(timestamp)"
    fi
    echo "Log file: ${LOG_FILE}"
}

error_handler() {
    local lineno=$1
    local exit_code=$2
    log "❌ Error occurred at line ${lineno}. Exit code: ${exit_code}"
    exit "$exit_code"
}

# ------------------- Argument parsing -------------------
for arg in "$@"; do
    case "$arg" in
        --dry-run) 
            DRY_RUN=true 
            ;;
        --help) 
            print_help
            exit 0 
            ;;
        *) 
            echo "Unknown option: ${arg}" 
            print_help
            exit 1 
            ;;
    esac
done

touch "$LOG_FILE" 2>/dev/null || {
    echo "Error: cannot write to log file ${LOG_FILE}"
    exit 1
}

trap cleanup EXIT
trap 'error_handler ${LINENO} $?' ERR

# ------------------- Begin -------------------
log ""
log "========== System Cleanup Started: $(timestamp) =========="
log "Hostname: $(hostname)"
log "User: $(whoami)"
log "Dry-run mode: ${DRY_RUN}"
log ""

# ------------------- Cleanup Tasks -------------------
clear_package_cache() {
    header "Package Cache Cleanup"
    if command -v apt-get &> /dev/null; then
        log "➤ sudo apt-get autoclean"
        $DRY_RUN || sudo apt-get autoclean
    elif command -v pacman &> /dev/null; then
        log "➤ sudo pacman -Sc --noconfirm"
        $DRY_RUN || sudo pacman -Sc --noconfirm
    elif command -v dnf &> /dev/null; then
        log "➤ sudo dnf clean all"
        $DRY_RUN || sudo dnf clean all
    elif command -v brew &> /dev/null; then
        log "➤ brew cleanup"
        $DRY_RUN || brew cleanup
    elif command -v yum &> /dev/null; then
        log "➤ sudo yum clean all"
        $DRY_RUN || sudo yum clean all
    elif command -v zypper &> /dev/null; then
        log "➤ sudo zypper clean --all"
        $DRY_RUN || sudo zypper clean --all
    else
        log "⚠️  Unsupported package manager. Skipping package cache cleanup."
    fi
}

clear_user_cache() {
    header "User Cache Cleanup"
    local cache_dir="${HOME}/.cache"
    if [[ -d "$cache_dir" ]]; then
        log "➤ rm -rf ${cache_dir}/*"
        $DRY_RUN || find "$cache_dir" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
    else
        log "ℹ️  No user cache directory found: ${cache_dir}"
    fi
}

clear_thumbnail_cache() {
    header "Thumbnail Cache Cleanup"
    local dir="${HOME}/.cache/thumbnails"
    if [[ -d "$dir" ]]; then
        log "➤ rm -rf ${dir}/*"
        $DRY_RUN || rm -rf "${dir}/"*
    else
        log "ℹ️  No thumbnail cache directory found: $dir"
    fi
}

clear_tmp_files() {
    header "Temporary Files Cleanup"
    log "➤ sudo find /tmp -type f -atime +7 -delete"
    if $DRY_RUN; then
        sudo find /tmp -type f -atime +7
    else
        sudo find /tmp -type f -atime +7 -delete
    fi
}

# ------------------- Prompts -------------------
if prompt "Do you want to clear the package cache?"; then
    clear_package_cache
    log "✅ Package cache cleared."
    log ""
else
    log "⏩ Skipped package cache cleanup."
    log ""
fi

if prompt "Do you want to delete all user cache files?"; then
    clear_user_cache
    log "✅ User cache cleared."
    log ""
else
    clear_thumbnail_cache
    log "🧹 Thumbnail cache cleared."
    log ""
fi

if prompt "Do you want to delete temporary files older than 7 days?"; then
    clear_tmp_files
    log "✅ Temporary files cleaned."
    log ""
else
    log "⏩ Skipped temporary files cleanup."
    log ""
fi

SUCCESS=true
