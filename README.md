# Manjaro_By_MM

Project files for the Manjaro_By_MM desktop: the `Numix_By_MM` GTK/xfwm4
theme, the `Vertex-Maia` icon theme, the `BleuFear` theme (moved here from
[maxfierke/BleuFear](https://github.com/maxfierke/BleuFear)) and the
whisker menu icons.

Everything here targets **Manjaro with Xfce 4.20.x** (GTK 3.24, xfwm4 4.20).
It is not a Gentoo/Catalyst asset.

## Install

```sh
./install.sh            # Numix_By_MM + Vertex-Maia, whiskermenu_manjaro1
./install.sh bleufear   # BleuFear + Vertex-Maia, whiskermenu_manjaro2
```

The script copies the themes into `${XDG_DATA_HOME:-~/.local/share}/themes`,
the icon theme into `.../icons`, rebuilds the icon cache, selects the GTK and
xfwm4 themes, and points the whisker menu plugin at the icon that belongs to
the theme. No root is needed. Manual installs work too: copy `Numix_By_MM`,
`BleuFear` and `Vertex-Maia` into those two directories.

## Xfce 4.20 support

Xfce 4.20 moved to GTK 3.24 while these themes were written for GTK 3.6-3.20,
so each one needed the same three things: a GTK 3.24 stylesheet, a complete
xfwm4 4.20 `themerc`, and a GTK 4 layer for GTK4 applications.

### Numix_By_MM

- `gtk-3.20/gtk.css` and `gtk-dark.css` used to import a stylesheet that only
  exists inside `gtk.gresource`. They now import the identical plain-text
  `gtk-3.20/dist/gtk.css` (asset urls still resolve to `gtk-3.20/assets`), so
  the theme can be edited without `glib-compile-resources`.
- `gtk-3.20/dist/xfce-4.20.css` is new: panel, tasklist, pager, whisker menu,
  xfce4-notifyd, Thunar and the GTK 3.24 widgets the 2016 sheet never styled
  (headerbar, popover, switch, levelbar, `placessidebar row:selected`, ...).
- 18 GTK 2 style properties (`-GtkWindow-resize-grip-height` and friends) were
  removed from both dist stylesheets: GTK 3.24 rejects them and logs
  "not a valid property name".
- The 32 `-gtk-gradient()` calls (removed in GTK 3.20) were translated to
  `radial-gradient()`. The old radius argument has no CSS equivalent, so the
  radio/check ripples now fill the widget instead of a small circle.
- `gtk-4.0/gtk.css` and `gtk-4.0/gtk-dark.css` are new (GTK4 apps).
- `xfwm4/themerc` now lists the full xfwm4 4.20 key set (`frame_border_top`,
  `title_alignment`, `shadow_opacity`, `maximized_offset`, ...). xfwm4 silently
  falls back to defaults for missing keys, which shows up as a misaligned
  titlebar rather than as an error.
- `index.theme` pointed `GtkTheme`/`MetacityTheme` at `Numix` while the
  directory is `Numix_By_MM`; it now names the theme correctly and pairs it
  with `IconTheme=Vertex-Maia`.

### BleuFear

- `gtk-3.0/xfce-4.20.css` is new and imported last from `gtk.css`: the same
  panel/whiskermenu/notifyd/Thunar work plus the GTK 3.24 widgets.
- 76 GTK 2 style properties and `engine:` were removed from `gtk-widgets.css`,
  `apps/gnome-applications.css` and `apps/granite-widgets.css`; the four
  `-gtk-gradient()` calls in `apps/nemo.css` became `linear-gradient()`.
- `gtk-4.0/gtk.css` is new; `gtk-4.0/gtk-dark.css` imports it, since BleuFear is
  a dark-only theme.
- `xfwm4/themerc` gained the 4.20 keys (its original values are kept) and
  `index.theme` gained `XfwmTheme=BleuFear`.

### Vertex-Maia

- `apps/*/whiskermenu_manjaro1.png` and `whiskermenu_manjaro2.png` are new at
  16, 22, 24, 48 and 200 px.
- The file-manager family (`file-manager`, `system-file-manager`,
  `user-file-manager`, `thunar`, `thunar-filemanager`, `xfce-filemanager`,
  `nautilus`, `caja-actions`, `kfm`, `redhat-filemanager`) and the green
  variants now use the Manjaro green instead of the old purple/emerald, so the
  green is what you get by default when the theme is selected.
- `index.theme`: `Inherits=Adwaita,breeze,gnome,hicolor` (Adwaita supplies the
  symbolic icons GTK 3.24 asks for), and the `devices`, `emblems`, `mimetypes`
  and `status` sections were all labelled `Context=Categories` - corrected to
  their real contexts.
- The checked-in `icon-theme.cache` was deleted: it was built before the new
  icons existed and makes Gtk miss them until it is regenerated
  (`gtk-update-icon-cache -f -t Vertex-Maia`).

## Colours and icon names

The accent is Manjaro green `#0cef0a`, sampled from `whiskermenu_manjaro1.png`
(hover `#2ef52c`, active `#0bcf09`). In the GTK themes it is one place per
sheet: the `@define-color accent_*` block at the top of `xfce-4.20.css`.
Selection text is dark (`#1c1c1c`) because white on `#0cef0a` is about 1.6:1.

| Theme        | GTK theme         | xfwm4 theme   | whisker menu icon      |
| ------------ | ----------------- | ------------- | ---------------------- |
| Numix_By_MM  | `Numix_By_MM`     | `Numix_By_MM` | `whiskermenu_manjaro1` |
| BleuFear     | `BleuFear`        | `BleuFear`    | `whiskermenu_manjaro2` |

The whisker menu icon is a panel setting (`/plugins/plugin-<n>/menu-icon` in
the `xfce4-panel` channel), not part of a GTK theme, so selecting a theme does
not change it on its own - `install.sh` sets it for you.

## Not verified

The stylesheets were checked statically (import chains resolve, braces and
parentheses balance, every `@token` is defined, no removed GTK 2/3.18 syntax
left) on a machine without GTK. They have not been rendered on Xfce 4.20 here.
