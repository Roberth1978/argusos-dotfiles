# Dotfiles ArgusOS Hyprland

Nuestro propio escritorio Hyprland con identidad Argus, inspirado en la idea
de Omarchy (un escritorio completo, coherente y listo para trabajar, con
temas que tiñen todo) pero con código y temas propios: no se copia código de
Omarchy; las ideas tomadas son el concepto de tema global en caliente y el
tema generado desde una imagen.

Funciona en **Arch Linux** y **Debian** (testing; en estable Hyprland puede
no estar o ser viejo). Teclado US, todo lo demás en español.

## Qué trae

- Hyprland (configuración Lua, Hyprland ≥ 0.55) con animaciones y bordes
  degradados, Waybar con clics (clima de Juárez, hora/calendario, red,
  Bluetooth, volumen, brillo, batería con salud, Ajustes, Energía), foot,
  fuzzel, mako, wlogout, fastfetch con Argus.
- Temas Argus: Pastel Nocturno (defecto, con Argus), Tokyo Night y
  Catppuccin Mocha, con fondos de pantalla propios.
- `argusos-tema-imagen` (Super+Shift+T): extrae los colores de una imagen,
  genera el tema y la pone de fondo. `--restaurar` vuelve atrás.
- `argusos-red` (Super+W), `argusos-energia` (Super+Shift+E),
  `argusos-ajustes` (Super+,), ayuda Super+H y PDF Super+Shift+H.
- Plymouth Argus (tema Pastel Nocturno) y asteriscos en sudo, opcionales.

## Instalación

```bash
unzip argusos-dotfiles-hyprland.zip
cd argusos-dotfiles
./instalar.sh            # paquetes + dotfiles, con respaldo previo
```

Opciones: `--solo-dotfiles` (no instala paquetes), `--seco` (muestra lo que
haría, sin tocar nada), `--plymouth`, `--sudo-asteriscos`.

El instalador detecta Arch (pacman, con actualización completa `-Syu`) o
Debian (apt), respalda tu `~/.config` anterior en
`~/respaldo-argusos-dotfiles-<fecha>/` y no borra nada tuyo. Es idempotente:
puedes correrlo otra vez.

Al terminar, cierra sesión y entra a Hyprland desde tu gestor de arranque
(greetd+tuigreet quedan instalados, pero el instalador no cambia tu gestor
actual; actívalo tú con `sudo systemctl enable greetd` si lo quieres).

## Atajos principales

Super+H ayuda · Super+Enter terminal · Super+D lanzador · Super+B Firefox ·
Super+E archivos · Super+W red · Super+, ajustes · Super+Shift+T tema desde
imagen · Super+Shift+E energía · Super+L bloquear. Lista completa en
`assets/atajos.txt` y el PDF.

## Temas

```bash
argusos-tema pastel-nocturno --argus   # también: tokyo-night, catppuccin-mocha
argusos-tema-imagen ~/Imágenes/foto.jpg
argusos-tema-imagen --restaurar
```

## Plymouth

`./instalar.sh --plymouth` copia el tema. En Arch añade `plymouth` a HOOKS
en `/etc/mkinitcpio.conf` y corre
`sudo plymouth-set-default-theme -R pastel-nocturno`. En Debian corre
`sudo update-initramfs -u`. En ambos añade `quiet splash` al kernel.

## Desinstalar / restaurar

Copia de vuelta tu respaldo sobre `~/.config` y borra `~/.local/bin/argusos-*`
y `~/.local/share/argusos/`. Los paquetes quedan; quítalos con pacman/apt si
quieres.
