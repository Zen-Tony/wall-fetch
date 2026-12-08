# wall-fetch

Buscador y descargador de wallpapers de [Wallhaven](https://wallhaven.cc) en terminal,
hecho con **fzf** + **gum**, con preview de imágenes en kitty.

- **Buscar** por tags (`mountains`, `+anime -girl`, `id:37`…) y ordenar por relevancia, favoritos, vistas, fecha, top o aleatorio.
- **Top**, **Recientes** y **Aleatorio** con un toque.
- **Mis wallpapers**: explora lo descargado con preview, aplícalo de fondo o bórralo.
- **Ajustes**: categorías, pureza, resolución mínima, aspecto, rango del top, carpeta y API key.

## Teclas en la lista

| Tecla      | Acción                              |
|------------|-------------------------------------|
| `TAB`      | marcar varios                       |
| `ENTER`    | descargar lo marcado                |
| `CTRL-N/P` | página siguiente / anterior         |
| `CTRL-W`   | descargar y poner de fondo          |
| `CTRL-O`   | abrir en wallhaven.cc               |
| `CTRL-L`   | cambiar vista: lado · arriba · completa |
| `ESC`      | volver al menú                      |

## Instalar

```bash
git clone <tu-repo> ~/wall-fetch
cd ~/wall-fetch
./install.sh
```

Instala lo que falte (fzf, gum, kitty, curl, python3 y opcionalmente swww), copia el script a
`~/.local/bin`, crea el `.desktop` y agrega una regla de ventana (clase `wall-fetch`, flotante y
centrada) a `~/.config/hypr/rules.lua`, `hyprland.lua` o `hyprland.conf`. Se puede correr varias veces.

## Desinstalar

```bash
./install.sh --uninstall
```

## Detalles

- Descargas: `~/Pictures/wallpapers/` (cambiable en Ajustes).
- Config: `~/.config/wall-fetch/config` · Caché de miniaturas: `~/.cache/wall-fetch/`.
- Para aplicar el fondo usa lo primero que encuentre: `awww`, `swww`, `hyprpaper`, `swaybg`, Plasma o GNOME.
- Sin kitty, el preview usa `chafa` si está instalado.
- Contenido sketchy/nsfw requiere una API key de wallhaven.cc/settings/account.
