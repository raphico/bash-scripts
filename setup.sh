#! /usr/bin/env bash

# setup.sh makes all scripts executable and optionally symlinks to ~/bin

set -euo pipefail

SCRIPT_NAME=$(basename $0)
BIN_DIR="${HOME}/bin"
DRY_RUN=false
INTERACTIVE=false

# ------------------- Argument Parsing -------------------
for arg in "$@"; do
    case "$arg" in
        --dry-run)
            DRY_RUN=true
            ;;
        --interactive)
            INTERACTIVE=true
            ;;
        --help)
            echo "Usage: ${SCRIPT_NAME} [--dry-run] [--interactive]"
            exit 0
            ;;
        *)
            echo "Unknown option: ${arg}"
            echo "Usage: ${SCRIPT_NAME} [--dry-run] [--interactive]"
            exit 1
            ;;
    esac
done

# ------------------- Set Executable -------------------
echo "setting executable permissions on all .sh files..."

# make all .sh files executable (excluding the setup file)
find . -type f -name "*.sh" ! -name "$SCRIPT_NAME" | while read -r script; do
    echo "➤ chmod +x ${script}"
    $DRY_RUN || chmod +x "$script"
done

# ------------------- Symlinking -------------------
add_symlink() {
    for script in $(find . -type f -name "*.sh" ! -name "$SCRIPT_NAME"); do
        script_name=$(basename "$script")

        if $INTERACTIVE; then
            read -p "Link $script_name to $BIN_DIR? (y/n): " link_confirm
            [[ ! "$link_confirm" =~ ^[Yy]([Ee][Ss])?$ ]] && continue
        fi

        echo "➤ ln -sf $(realpath "$script") $BIN_DIR/$script_name"
        $DRY_RUN || ln -sf "$(realpath "$script")" "$BIN_DIR/$script_name"
    done
}

# ------------------- Prompt for Symlinks -------------------
while true; do
    read -p "Do you want to symlink scripts to ${BIN_DIR}? (y/n): " confirm
    case "${confirm}" in
        [Yy]|[Yy][Ee][Ss])
            $DRY_RUN || mkdir -p "$BIN_DIR"
            add_symlink
            break
            ;;
        [Nn]|[Nn][Oo])
            echo "Skipping symlinking."
            break
            ;;
        *)
            echo "Invalid input. Please enter yes or no."
            ;;
    esac
done

echo "Setup complete."
