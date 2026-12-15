#!/usr/bin/env bash
# ==============================================================================
# Script: 23-gnome-extensions-tweaks.sh
# Objetivo: Instalar Extension Manager (Flatpak), GNOME Tweaks (gnome-tweaks)
#           y el conjunto de extensiones de GNOME Shell mediante DNF en Fedora,
#           con confirmación segura antes de reiniciar.
# ==============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

if [[ "$EUID" -eq 0 ]]; then
  log_error "Ejecuta este script como usuario normal (usará sudo cuando corresponda)."
  exit 1
fi

for cmd in dnf flatpak sudo; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    log_error "No se encontró '$cmd'. Este script está pensado para Fedora."
    exit 1
  fi
done

sudo -v

log_info "1/3 Asegurando repositorio Flathub e instalando Extension Manager..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y --noninteractive --or-update flathub com.mattjakeman.ExtensionManager

log_info "2/3 Instalando GNOME Tweaks..."
sudo dnf install -y gnome-tweaks

log_info "3/3 Instalando extensiones de GNOME Shell vía DNF..."
GNOME_EXTENSIONS=(
  gnome-shell-extension-appindicator
  gnome-shell-extension-apps-menu
  gnome-shell-extension-caffeine
  gnome-shell-extension-blur-my-shell
  gnome-shell-extension-dash-to-dock
  gnome-shell-extension-drive-menu
  gnome-shell-extension-gpaste
  gnome-shell-extension-gsconnect
  gnome-shell-extension-launch-new-instance
  gnome-shell-extension-logo-menu
  gnome-shell-extension-places-menu
  gnome-shell-extension-tiling-assistant
  gnome-shell-extension-user-theme
)

sudo dnf install -y --skip-unavailable "${GNOME_EXTENSIONS[@]}"

log_info "Instalación de Extension Manager, GNOME Tweaks y extensiones completada."
log_warn "Es recomendable reiniciar la sesión o el equipo para que GNOME Shell reconozca las nuevas extensiones."
read -r -p "¿Deseas reiniciar ahora mismo? [s/N]: " respuesta
case "${respuesta,,}" in
  s|si|sí|y|yes)
    log_info "Reiniciando el sistema..."
    sudo reboot
    ;;
  *)
    log_info "Reinicio pospuesto. Puedes activar y configurar las extensiones desde Extension Manager o Retoques (Tweaks)."
    ;;
esac