#!/usr/bin/env bash
# Manjaro_By_MM - theme installer for Xfce 4.20.x
#
# Usage:
#   ./install.sh                          # User install: Numix_By_MM + Vertex-Maia
#   ./install.sh bleufear                 # User install: BleuFear + Vertex-Maia
#   sudo ./install.sh --system            # System-wide install (/usr/share)
#   ./install.sh --destdir /path/overlay  # Stage into a manjaro-tools overlay

set -euo pipefail

REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ICON_THEME="Vertex-Maia"
THEME_CHOICE="numix"
INSTALL_MODE="user"
DEST_DIR=""

usage() {
    sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit "${1:-0}"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        numix|bleufear)
            THEME_CHOICE="$1"
            shift
            ;;
        --system)
            INSTALL_MODE="system"
            shift
            ;;
        --destdir)
            INSTALL_MODE="destdir"
            DEST_DIR="${2:?--destdir requires a path}"
            shift 2
            ;;
        -h|--help|help)
            usage 0
            ;;
        *)
            echo "Unknown option or theme: $1" >&2
            usage 2
            ;;
    esac
done

case "$INSTALL_MODE" in
    user)
        BASE_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
        ;;
    system)
        BASE_DATA_DIR="/usr/share"
        ;;
    destdir)
        BASE_DATA_DIR="${DEST_DIR%/}/usr/share"
        ;;
esac

THEME_DIR="$BASE_DATA_DIR/themes"
ICON_DIR="$BASE_DATA_DIR/icons"

install_payload() {
    mkdir -p "$THEME_DIR" "$ICON_DIR"
    rm -rf "$THEME_DIR/Numix_By_MM" "$THEME_DIR/BleuFear" "$ICON_DIR/$ICON_THEME"
    cp -R "$REPO_DIR/Numix_By_MM" "$THEME_DIR/"
    cp -R "$REPO_DIR/BleuFear" "$THEME_DIR/"
    cp -R "$REPO_DIR/$ICON_THEME" "$ICON_DIR/"

    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t "$ICON_DIR/$ICON_THEME" >/dev/null
        echo "Icon cache rebuilt for $ICON_THEME in $ICON_DIR"
    else
        echo "gtk-update-icon-cache not found: GTK will scan icons at runtime"
    fi
}

apply_settings() {
    local gtk_theme=$1 wm_theme=$2 menu_icon=$3

    if [[ "$INSTALL_MODE" != "user" ]]; then
        echo "Staged themes into $BASE_DATA_DIR (skipping live xfconf-query)."
        return 0
    fi

    if ! command -v xfconf-query >/dev/null 2>&1; then
        echo "xfconf-query not found: select $gtk_theme in Settings > Appearance / Window Manager"
        return 0
    fi

    xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "$gtk_theme"
    xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "$ICON_THEME"
    xfconf-query -c xfwm4 -p /general/theme -n -t string -s "$wm_theme"

    local props
    props=$(xfconf-query -c xfce4-panel -l 2>/dev/null \

        | sed -n 's#^\(/plugins/plugin-[0-9][0-9]*/menu-icon\)$#\1#p' || true)

    if [[ -z "$props" ]]; then
        echo "No whisker menu plugin detected: add it to your panel and rerun."
    else
        for prop in $props; do
            xfconf-query -c xfce4-panel -p "$prop" -n -t string -s "$menu_icon"
            echo "$prop -> $menu_icon"
        done
        command -v xfce4-panel >/dev/null 2>&1 && xfce4-panel -r || true
    fi

    echo "Applied: gtk=$gtk_theme wm=$wm_theme icons=$ICON_THEME whiskermenu=$menu_icon"
}

install_payload
if [[ "$THEME_CHOICE" == "bleufear" ]]; then
    apply_settings BleuFear BleuFear whiskermenu_manjaro2
else
    apply_settings Numix_By_MM Numix_By_MM whiskermenu_manjaro1
fi
