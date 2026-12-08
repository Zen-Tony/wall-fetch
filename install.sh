#!/usr/bin/env bash
# Instala wall-fetch (buscador de wallpapers de Wallhaven con fzf + gum)
# + lanzador .desktop + regla de Hyprland para que flote centrada.
#
#   ./install.sh              instalar / actualizar
#   ./install.sh --uninstall  quitar todo
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
HYPR_DIR="$HOME/.config/hypr"
CLASS="wall-fetch"
SIZE_W=1500
SIZE_H=900
MARK_BEGIN="# >>> wall-fetch >>>"
MARK_END="# <<< wall-fetch <<<"

info() { printf '\033[1;35m::\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*"; }

# ---------- detectar archivo de config de Hyprland ----------
hypr_target() {
  if   [[ -f $HYPR_DIR/rules.lua ]];      then echo "$HYPR_DIR/rules.lua lua"
  elif [[ -f $HYPR_DIR/hyprland.lua ]];   then echo "$HYPR_DIR/hyprland.lua lua"
  elif [[ -f $HYPR_DIR/hyprland.conf ]];  then echo "$HYPR_DIR/hyprland.conf conf"
  fi
}

# Los marcadores usan '#', así que en Lua se escriben como comentario '--'
markers() { # $1 = lua|conf
  if [[ $1 == lua ]]; then echo "-- ${MARK_BEGIN#\# }|-- ${MARK_END#\# }"
  else echo "$MARK_BEGIN|$MARK_END"; fi
}

remove_hypr_rule() {
  local target=$1 kind=$2 b e
  IFS='|' read -r b e < <(markers "$kind")
  if grep -qF -- "$b" "$target"; then
    sed -i "\|^$b\$|,\|^$e\$|d" "$target"
    ok "Regla de Hyprland quitada de $target"
  fi
}

add_hypr_rule() {
  local target=$1 kind=$2 b e
  IFS='|' read -r b e < <(markers "$kind")
  remove_hypr_rule "$target" "$kind" >/dev/null   # idempotente
  cp "$target" "$target.bak"
  if [[ $kind == lua ]]; then
    cat >> "$target" <<EOF

$b
-- wall-fetch flotando y centrada
hl.window_rule({
    name   = "float-$CLASS",
    match  = { class = "^$CLASS\$" },

    float  = true,
    size   = "$SIZE_W $SIZE_H",
    center = true,
})
$e
EOF
  else
    cat >> "$target" <<EOF

$b
windowrule = match:class ^($CLASS)\$, float on, size $SIZE_W $SIZE_H, center on
$e
EOF
  fi
  ok "Regla de Hyprland añadida a $target (respaldo: $target.bak)"
}

hypr_reload() {
  if command -v hyprctl >/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    hyprctl reload >/dev/null
    local errs; errs=$(hyprctl configerrors 2>/dev/null || true)
    [[ -z ${errs//[[:space:]]/} ]] && ok "Hyprland recargado sin errores" \
      || warn "Hyprland reporta errores de config:\n$errs"
  fi
}

# ---------- desinstalar ----------
if [[ ${1:-} == --uninstall ]]; then
  rm -f "$BIN_DIR/wall-fetch" "$APP_DIR/wall-fetch.desktop"
  ok "Script y lanzador eliminados"
  if read -r target kind < <(hypr_target); then remove_hypr_rule "$target" "$kind"; hypr_reload; fi
  warn "Tu config (~/.config/wall-fetch), caché (~/.cache/wall-fetch) y wallpapers descargados no se tocaron."
  exit 0
fi

# ---------- dependencias ----------
missing=()
for dep in fzf gum kitty curl python3; do command -v "$dep" >/dev/null || missing+=("$dep"); done
if ((${#missing[@]})); then
  if command -v pacman >/dev/null; then
    info "Instalando dependencias: ${missing[*]}"
    sudo pacman -S --needed "${missing[@]}"
  else
    warn "Faltan: ${missing[*]} (instálalas con tu gestor de paquetes)"; exit 1
  fi
fi
ok "fzf, gum, kitty, curl y python3 presentes"

if ! command -v awww >/dev/null && ! command -v swww >/dev/null \
   && ! command -v hyprpaper >/dev/null && ! command -v swaybg >/dev/null; then
  warn "No hay awww/swww/hyprpaper/swaybg: podrás bajar wallpapers pero no aplicarlos."
  if command -v pacman >/dev/null; then
    read -rp "¿Instalar swww ahora? [S/n] " ans
    if [[ ${ans,,} != n* ]]; then
      sudo pacman -S --needed swww
      ok "swww instalado (agrega 'swww-daemon' al autostart de Hyprland)"
    fi
  fi
fi

# ---------- script ----------
mkdir -p "$BIN_DIR" "$APP_DIR"
install -Dm755 "$REPO_DIR/bin/wall-fetch" "$BIN_DIR/wall-fetch"
ok "Script copiado a $BIN_DIR"
[[ :$PATH: == *":$BIN_DIR:"* ]] || warn "$BIN_DIR no está en tu PATH (el .desktop igual funciona)."

# ---------- lanzador ----------
cat > "$APP_DIR/wall-fetch.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Wallhaven Fetcher
GenericName=Wallpapers
Comment=Busca y descarga wallpapers de Wallhaven con fzf + gum
Exec=kitty --class $CLASS --title "Wallhaven Fetcher" -e $BIN_DIR/wall-fetch
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=Graphics;Utility;
Keywords=wallpaper;wallhaven;fondo;
EOF
command -v update-desktop-database >/dev/null && update-desktop-database "$APP_DIR" 2>/dev/null || true
ok "Lanzador creado en $APP_DIR"

# ---------- Hyprland ----------
if read -r target kind < <(hypr_target); then
  add_hypr_rule "$target" "$kind"
  hypr_reload
else
  warn "No encontré config de Hyprland en $HYPR_DIR; me salto la regla de ventana."
fi

echo
ok "Listo. Busca \"Wallhaven Fetcher\" en tu launcher o corre: wall-fetch"
