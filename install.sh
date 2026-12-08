#!/usr/bin/env bash
# Manjaro_By_MM - theme installer for Xfce 4.20.x
#
# Installs the themes and the Vertex-Maia icon theme, selects them, and sets the
# whisker menu icon that belongs to the selected theme:
#
#   ./install.sh            # Numix_By_MM + Vertex-Maia, whiskermenu_manjaro1
#   ./install.sh bleufear   # BleuFear + Vertex-Maia, whiskermenu_manjaro2
#
# Nothing here needs root: everything goes into $XDG_DATA_HOME (default
# ~/.local/share), which Xfce 4.20 searches before /usr/share.

set -euo pipefail

REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
THEME_DIR="$DATA_HOME/themes"
ICON_DIR="$DATA_HOME/icons"

ICON_THEME=Vertex-Maia

usage() {
    sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit "${1:-0}"
}

install_payload() {
    mkdir -p "$THEME_DIR" "$ICON_DIR"
    rm -rf "$THEME_DIR/Numix_By_MM" "$THEME_DIR/BleuFear" "$ICON_DIR/$ICON_THEME"
    cp -R "$REPO_DIR/Numix_By_MM" "$THEME_DIR/"
    cp -R "$REPO_DIR/BleuFear" "$THEME_DIR/"
    cp -R "$REPO_DIR/$ICON_THEME" "$ICON_DIR/"
    # The icon cache in git is stale after adding the whiskermenu icons;
    # Gtk will fall back to a slow scan without a current cache file.
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t "$ICON_DIR/$ICON_THEME" >/dev/null
        echo "icon cache rebuilt for $ICON_THEME"
    else
        echo "gtk-update-icon-cache not found: Gtk will scan the icon theme on each start"
    fi
}

apply_settings() {
    local gtk_theme=$1 wm_theme=$2 menu_icon=$3
    if ! command -v xfconf-query >/dev/null 2>&1; then
        echo "xfconf-query not found: set the theme in Settings > Appearance / Window Manager"
        return 0
    fi

    xfconf-query -c xsettings -p /Net/ThemeName -s "$gtk_theme"
    xfconf-query -c xsettings -p /Net/IconThemeName -s "$ICON_THEME"
    xfconf-query -c xfwm4 -p /general/theme -s "$wm_theme"

    # whisker menu icon: the plugin property is /plugins/plugin-<n>/menu-icon
    local props
    props=$(xfconf-query -c xfce4-panel -l \
        | sed -n 's#^\(/plugins/plugin-[0-9][0-9]*/menu-icon\)$#\1#p')
    if [ -z "$props" ]; then
        echo "no whisker menu plugin found: add one, then rerun this script"
    else
        for prop in $props; do
            xfconf-query -c xfce4-panel -p "$prop" -s "$menu_icon"
            echo "$prop -> $menu_icon"
        done
        command -v xfce4-panel >/dev/null 2>&1 && xfce4-panel -r || true
    fi
    echo "gtk=$gtk_theme wm=$wm_theme icons=$ICON_THEME whiskermenu=$menu_icon"
}

case "${1:-numix}" in
    numix)
        install_payload
        apply_settings Numix_By_MM Numix_By_MM whiskermenu_manjaro1
        ;;
    bleufear)
        install_payload
        apply_settings BleuFear BleuFear whiskermenu_manjaro2
        ;;
    -h|--help|help)
        usage 0
        ;;
    *)
        echo "unknown theme: $1" >&2
        usage 2
        ;;
esac
