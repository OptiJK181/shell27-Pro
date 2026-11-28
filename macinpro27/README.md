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
scripts/        install, patch.py, ctl, doctor
docs/           PLAN.md
```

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
