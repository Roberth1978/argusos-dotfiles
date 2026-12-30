#!/usr/bin/env bash
# Dotfiles ArgusOS Hyprland — instalador para Arch Linux y Debian (testing).
# Idempotente: respalda lo existente antes de tocar y no borra nada tuyo.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
SOLO=0; SECO=0; PLYMOUTH=0; SUDO_AST=0
for a in "$@"; do case "$a" in
  --solo-dotfiles) SOLO=1;;
  --seco|--dry-run) SECO=1;;
  --plymouth) PLYMOUTH=1;;
  --sudo-asteriscos) SUDO_AST=1;;
  -h|--help) echo "Uso: ./instalar.sh [--solo-dotfiles] [--seco] [--plymouth] [--sudo-asteriscos]"; exit 0;;
  *) echo "Opción desconocida: $a" >&2; exit 2;;
esac; done
run(){ if [ "$SECO" = 1 ]; then echo "[seco] $*"; else "$@"; fi; }

# --- Detectar distro ---
DISTRO=""
if [ -r /etc/os-release ]; then . /etc/os-release; case " ${ID:-} ${ID_LIKE:-} " in
  *" arch "*) DISTRO=arch;; *" debian "*) DISTRO=debian;; esac; fi
[ -n "$DISTRO" ] || { echo "Distro no soportada: se espera Arch o Debian." >&2; exit 1; }
echo "Distro detectada: $DISTRO"

# --- Paquetes (nombres verificados por distro) ---
ARCH_PKGS=(hyprland xorg-xwayland xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk polkit hyprpolkitagent qt6-wayland waybar fuzzel zenity mako swaybg grim slurp wl-clipboard cliphist swaylock swayidle wlogout brightnessctl playerctl nwg-look foot imagemagick firefox firefox-i18n-es-mx thunar thunar-archive-plugin gvfs gvfs-mtp udisks2 tumbler file-roller mousepad imv zathura zathura-pdf-poppler mpv networkmanager libnotify bluez bluez-utils blueman pipewire pipewire-pulse wireplumber pavucontrol cups sane power-profiles-daemon upower fwupd flatpak plymouth fastfetch papirus-icon-theme arc-gtk-theme noto-fonts noto-fonts-emoji ttf-jetbrains-mono python-pillow greetd greetd-tuigreet)
DEBIAN_PKGS=(hyprland xwayland xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk polkitd hyprpolkitagent qt6-wayland waybar fuzzel zenity mako-notifier swaybg grim slurp wl-clipboard cliphist swaylock swayidle wlogout brightnessctl playerctl nwg-look foot imagemagick firefox-esr firefox-esr-l10n-es-mx thunar thunar-archive-plugin gvfs gvfs-backends udisks2 tumbler file-roller mousepad imv zathura zathura-pdf-poppler mpv network-manager network-manager-tui libnotify-bin bluez blueman pipewire pipewire-pulse wireplumber pavucontrol cups sane-utils power-profiles-daemon upower fwupd flatpak plymouth fastfetch papirus-icon-theme arc-theme fonts-noto fonts-noto-color-emoji fonts-jetbrains-mono python3-pil greetd tuigreet)

if [ "$SOLO" = 0 ]; then
  if [ "$DISTRO" = debian ] && [ "$SECO" = 0 ]; then
    # La config es Lua: Hyprland < 0.55 no la lee (Debian estable trae uno viejo).
    CAND="$(apt-cache policy hyprland 2>/dev/null | awk '/Candidate:/{print $2}')"
    if [ -z "$CAND" ] || [ "$CAND" = "(none)" ] || \
       [ "$(printf '%s\n0.55\n' "${CAND%%+*}" | sort -V | head -1)" != "0.55" ]; then
      echo "Hyprland disponible: ${CAND:-ninguno}. Se necesita >= 0.55 (Debian testing)." >&2
      echo "En Debian estable la sesión arrancaría sin nuestra configuración; no sigo." >&2
      exit 1
    fi
  fi
  if [ "$DISTRO" = arch ]; then
    # Actualización completa: instalar contra una base vieja da 404 en Arch.
    run sudo pacman -Syu --needed "${ARCH_PKGS[@]}"
  else
    run sudo apt update
    run sudo apt install -y "${DEBIAN_PKGS[@]}"
  fi
  # Servicios (sin tocar tu gestor de arranque actual)
  for s in NetworkManager bluetooth; do run sudo systemctl enable "$s" || true; done
fi

# --- Respaldo + dotfiles ---
FECHA="$(date +%Y%m%d-%H%M%S)"
RESP="$HOME/respaldo-argusos-dotfiles-$FECHA"
run mkdir -p "$RESP" "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share/argusos/wallpapers" "$HOME/Imágenes/wallpapers"
for d in hypr waybar foot fuzzel mako wlogout fastfetch argusos gtk-3.0 xdg-desktop-portal; do
  if [ -e "$HOME/.config/$d" ]; then run cp -a "$HOME/.config/$d" "$RESP/"; fi
  run rm -rf "$HOME/.config/$d"
  run cp -a "$DIR/config/$d" "$HOME/.config/$d"
done
[ -e "$HOME/.config/mimeapps.list" ] && run cp -a "$HOME/.config/mimeapps.list" "$RESP/"
run cp -a "$DIR/config/mimeapps.list" "$HOME/.config/mimeapps.list"
if [ "$DISTRO" = arch ] && [ "$SECO" = 0 ]; then sed -i 's/firefox-esr\.desktop/firefox.desktop/g' "$HOME/.config/mimeapps.list"; fi
if compgen -G "$HOME/.local/bin/argusos-*" >/dev/null; then
  run mkdir -p "$RESP/bin"
  run cp -a "$HOME"/.local/bin/argusos-* "$RESP/bin/"
fi
run cp -a "$DIR"/bin/argusos-* "$HOME/.local/bin/"
run chmod +x "$HOME"/.local/bin/argusos-*
run cp -a "$DIR"/assets/wallpapers/. "$HOME/.local/share/argusos/wallpapers/"
run cp -a "$DIR"/assets/wallpapers/. "$HOME/Imágenes/wallpapers/"
run cp -a "$DIR/assets/argusos-logo.png" "$DIR/assets/atajos.pdf" "$DIR/assets/atajos.txt" "$HOME/.local/share/argusos/"
echo "Respaldo de tu configuración anterior: $RESP"

# --- Opcionales del sistema ---
if [ "$SUDO_AST" = 1 ]; then
  echo 'Defaults pwfeedback' | run sudo tee /etc/sudoers.d/argusos-pwfeedback >/dev/null
  run sudo chmod 440 /etc/sudoers.d/argusos-pwfeedback
  echo "Asteriscos en sudo activados (pwfeedback)."
fi
if [ "$PLYMOUTH" = 1 ]; then
  run sudo cp -a "$DIR/plymouth/pastel-nocturno" /usr/share/plymouth/themes/
  if [ "$DISTRO" = arch ]; then
    echo "Arch: añade 'plymouth' a HOOKS en /etc/mkinitcpio.conf (tras udev/systemd),"
    echo "luego: sudo plymouth-set-default-theme -R pastel-nocturno"
    echo "y añade 'quiet splash' a los parámetros del kernel de tu bootloader."
  else
    run sudo plymouth-set-default-theme pastel-nocturno || true
    run sudo update-initramfs -u
    echo "Debian: añade 'quiet splash' a GRUB_CMDLINE_LINUX_DEFAULT y sudo update-grub."
  fi
fi
echo "Listo. Cierra sesión y entra a Hyprland (o ejecuta: Hyprland). Emergencia: Super+H"
