#!/bin/sh

set -eu

SCRIPT_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd)
HOME_DIR=${HOME:?HOME must be set}
DRY_RUN=0
CONFIG_ONLY=0

usage() {
    cat <<'EOF'
Usage: ./bootstrap.sh [options]

Install the selected system packages and link the included home configuration.

Options:
  --dry-run       Print planned actions without changing the system
  --config-only   Link configuration without installing packages
  --help          Show this help
EOF
}

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --config-only) CONFIG_ONLY=1 ;;
        --help|-h) usage; exit 0 ;;
        *) fail "Unknown option: $1 (try --help)" ;;
    esac
    shift
done

[ "$DRY_RUN" -eq 1 ] || [ "$(id -u)" -ne 0 ] || fail "Run this script as your normal user, not as root."
[ -d "$HOME_DIR" ] || fail "Home folder does not exist: $HOME_DIR"

detect_family() {
    [ -r /etc/os-release ] || fail "Cannot identify this Linux distribution (/etc/os-release is missing)."
    # shellcheck disable=SC1091
    . /etc/os-release

    case "${ID:-}:${ID_LIKE:-}" in
        linuxmint:*|ubuntu:*|debian:*|*:debian*) PACKAGE_FAMILY=apt ;;
        fedora:*|*:fedora*) PACKAGE_FAMILY=dnf ;;
        arch:*|manjaro:*|*:arch*) PACKAGE_FAMILY=pacman ;;
        *) fail "This distribution is not supported yet: ${PRETTY_NAME:-unknown}. No changes were made." ;;
    esac
}

load_packages() {
    case "$PACKAGE_FAMILY" in
        apt) PACKAGE_FILE="$SCRIPT_DIR/packages/apt.txt" ;;
        dnf) PACKAGE_FILE="$SCRIPT_DIR/packages/dnf.txt" ;;
        pacman) PACKAGE_FILE="$SCRIPT_DIR/packages/pacman.txt" ;;
    esac
    [ -r "$PACKAGE_FILE" ] || fail "Package list is missing: $PACKAGE_FILE"
}

show_packages() {
    printf 'Packages from %s:\n' "$PACKAGE_FAMILY"
    while IFS= read -r package || [ -n "$package" ]; do
        case "$package" in ''|\#*) continue ;; esac
        printf '  %s\n' "$package"
    done < "$PACKAGE_FILE"
}

install_packages() {
    set --
    while IFS= read -r package || [ -n "$package" ]; do
        case "$package" in ''|\#*) continue ;; esac
        set -- "$@" "$package"
    done < "$PACKAGE_FILE"
    [ "$#" -gt 0 ] || fail "No packages are listed in $PACKAGE_FILE."

    case "$PACKAGE_FAMILY" in
        apt)
            command -v apt-get >/dev/null 2>&1 || fail "apt-get is not available."
            command -v sudo >/dev/null 2>&1 || fail "sudo is required to install packages."
            sudo apt-get update
            sudo apt-get install -y -- "$@"
            ;;
        dnf)
            command -v dnf >/dev/null 2>&1 || fail "dnf is not available."
            command -v sudo >/dev/null 2>&1 || fail "sudo is required to install packages."
            sudo dnf install -y "$@"
            ;;
        pacman)
            command -v pacman >/dev/null 2>&1 || fail "pacman is not available."
            command -v sudo >/dev/null 2>&1 || fail "sudo is required to install packages."
            sudo pacman -Syu --needed --noconfirm "$@"
            ;;
    esac
}

backup_name() {
    base=$1
    stamp=$(date '+%Y%m%d-%H%M%S')
    candidate="${base}.dotfiles-backup-${stamp}"
    suffix=1
    while [ -e "$candidate" ] || [ -L "$candidate" ]; do
        candidate="${base}.dotfiles-backup-${stamp}-${suffix}"
        suffix=$((suffix + 1))
    done
    printf '%s\n' "$candidate"
}

link_file() {
    source_file=$1
    target_file=$2
    [ -f "$source_file" ] || fail "Configuration source is missing: $source_file"

    if [ -L "$target_file" ] && [ "$(readlink "$target_file")" = "$source_file" ]; then
        printf 'Already linked: %s\n' "$target_file"
        return
    fi

    if [ -e "$target_file" ] || [ -L "$target_file" ]; then
        backup=$(backup_name "$target_file")
        if [ "$DRY_RUN" -eq 1 ]; then
            printf 'Would preserve %s as %s\n' "$target_file" "$backup"
        else
            mv "$target_file" "$backup"
            printf 'Preserved existing file as %s\n' "$backup"
        fi
    fi

    if [ "$DRY_RUN" -eq 1 ]; then
        printf 'Would link %s -> %s\n' "$target_file" "$source_file"
    else
        target_dir=$(dirname "$target_file")
        mkdir -p "$target_dir"
        ln -s "$source_file" "$target_file"
        printf 'Linked %s\n' "$target_file"
    fi
}

if [ "$CONFIG_ONLY" -eq 0 ]; then
    detect_family
    load_packages
    show_packages
fi

if [ "$DRY_RUN" -eq 1 ]; then
    printf '\nDry run: no packages will be installed and no files will be changed.\n'
else
    printf '\nThis will configure files in %s' "$HOME_DIR"
    [ "$CONFIG_ONLY" -eq 1 ] || printf ' and install packages using %s' "$PACKAGE_FAMILY"
    printf '. Continue? [y/N] '
    if ! read -r answer || [ "$answer" != y ] && [ "$answer" != Y ]; then
        printf 'Cancelled. No changes were made.\n'
        exit 0
    fi
fi

if [ "$CONFIG_ONLY" -eq 0 ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
        printf 'Would install the packages listed above using %s.\n' "$PACKAGE_FAMILY"
    else
        install_packages
    fi
fi

link_file "$SCRIPT_DIR/home/.bashrc" "$HOME_DIR/.bashrc"
link_file "$SCRIPT_DIR/home/.gitconfig" "$HOME_DIR/.gitconfig"
link_file "$SCRIPT_DIR/home/.vimrc" "$HOME_DIR/.vimrc"
link_file "$SCRIPT_DIR/home/.config/dotfiles/aliases.sh" "$HOME_DIR/.config/dotfiles/aliases.sh"
link_file "$SCRIPT_DIR/home/.config/git/ignore" "$HOME_DIR/.config/git/ignore"
link_file "$SCRIPT_DIR/agents/AGENTS.md" "$HOME_DIR/.config/ai/AGENTS.md"

printf '\nSetup %s.\n' "$([ "$DRY_RUN" -eq 1 ] && printf 'preview complete' || printf 'complete')"
