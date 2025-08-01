#! /usr/bin/env bash

# setup.sh makes all scripts executable and optionally symlinks to ~/bin

set -e

echo "setting executable permissions on all .sh files..."

SCRIPT_NAME=$(basename $0)

find . -type f -name "*.sh" ! -name "$SCRIPT_NAME" -exec chmod +x {} \;

BIN_DIR="${HOME}/bin"

add_symlink() {
    for script in $(find . -type f -name "*.sh" ! -name "$SCRIPT_NAME"); do
        local script_name
        script_name=$(basename "$script")
        ln -sf "$(realpath "$script")" "$BIN_DIR/$script_name"
        echo "Linked $script_name to $BIN_DIR"
    done
}

while true; do
    read -p "Do you want to symlink to ${BIN_DIR}? (y/n): " confirm
    case "${confirm}" in
        [Yy]|[Yy][Ee][Ss])
            add_symlink
            break
            ;;
        [Nn]|[Nn][Oo])
            break
            ;;
        *)
            echo "Invalid input. Please enter yes or no."
            ;;
    esac
done

echo "Setup complete."
