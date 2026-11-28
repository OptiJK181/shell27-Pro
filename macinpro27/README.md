# MacInPro27

Shell propio basado en nuestro perfil `shell27`, con estructura limpia y sin el
ecosistema invasivo del instalador original. Mitad semilla probada, mitad código
nuestro.

## Principios

- No usa `sudo`, `systemd`, `pkexec`, `pacman`, `pip`, hyprpm ni red.
- No toca greetd, Plymouth, Limine, discos, TLP ni la sesión diaria.
- Vive en `~/.config/quickshell/MacInPro27`, `~/.config/macinpro27` y
  `~/.local/share/macinpro27`.
- Los atajos se inyectan con `hyprctl eval` y se restauran al apagar.
- Toda change va en `scripts/` y se verifica en `scripts/doctor`.

## Estructura

```text
base-shell27/   semilla QML de shell27 (77 QML), sólo lectura
scripts/        install, patch.py, ctl, doctor, daily-ctl, macinpro27.lua
docs/           PLAN.md, hyprland.sha256
```

## Modo diario

`hyprland.lua` **no se toca** (hash en `docs/hyprland.sha256`). El switch cambia
sólo `~/.config/hypr/shell27-custom.lua` y guarda el original como
`shell27-custom.lua.macinpro27-backup`.

```sh
macinpro27-daily on     # activa el módulo propio; próximo login arranca solo
macinpro27-ctl on       # lo prende ya en la sesión actual
macinpro27-doctor
macinpro27-daily off    # vuelve al módulo shell27 original
```

El módulo quita `awww-daemon` para no cambiar el fondo elegido, usa el lock
compartido `shell27-lock` y deja los atajos del perfil.

## Probar

```sh
cd ~/Escritorio/mac-inpro27/macinpro27/scripts
./install install
macinpro27-doctor
macinpro27-ctl on
macinpro27-doctor
macinpro27-ctl off
```

## Atajos al encender

| Atajo | Acción |
|---|---|
| `Super+E` | Thunar |
| `Super+Shift+E` | eco |
| `Super+G` | Game Mode de MacInPro27 |
| `Super+B` | Helium |
| `Super+Alt+B` | barra |
| `Super+Alt+G` | Goldberg |

Al apagar vuelven los atajos originales sin recargar Hyprland.
