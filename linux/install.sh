#!/usr/bin/env bash
# BC2 Virtual Shifter - Linux installer
#   Install:    curl -fsSL https://raw.githubusercontent.com/dxD7/CYCPLUS-BC2-Virtual-Shifter/main/linux/install.sh | bash
#   Uninstall:  bash install.sh --uninstall
set -euo pipefail

RAW="${BC2_RAW:-https://raw.githubusercontent.com/dxD7/CYCPLUS-BC2-Virtual-Shifter/main}"
APP_DIR="$HOME/.local/share/bc2-shifter"
APP="$APP_DIR/bc2_virtual_shifter_linux.py"
BIN="$HOME/.local/bin/bc2-shifter"
DESKTOP="$HOME/.local/share/applications/bc2-shifter.desktop"
CONTAINER="${BC2_CONTAINER:-bc2}"

say() { printf '\033[1m==> %s\033[0m\n' "$*"; }
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

if [ "${1:-}" = "--uninstall" ]; then
  rm -rf "$APP_DIR" "$BIN" "$DESKTOP"
  say "Removed. If a distrobox container was used, remove it with: distrobox rm $CONTAINER"
  exit 0
fi

[ "$(id -u)" -ne 0 ] || die "Run this as your normal user, not root."
command -v curl >/dev/null || die "curl is required."

mkdir -p "$APP_DIR" "$(dirname "$BIN")" "$(dirname "$DESKTOP")"

say "Downloading the app"
curl -fsSL "$RAW/linux/bc2_virtual_shifter_linux.py" -o "$APP"

# --- Dependencies ----------------------------------------------------------
if [ -e /run/ostree-booted ]; then
  # Immutable distro (Bazzite, Silverblue, Kinoite...): use a distrobox container
  command -v distrobox >/dev/null || die "distrobox not found. Install it, then run this again."
  if ! distrobox list 2>/dev/null | grep -qw "$CONTAINER"; then
    say "Creating distrobox container '$CONTAINER' (first time takes a few minutes)"
    distrobox create --yes --name "$CONTAINER" --image fedora:42
  fi
  say "Installing dependencies in the container"
  distrobox enter -n "$CONTAINER" -- sudo dnf install -y python3-tkinter python3-evdev python3-pip
  distrobox enter -n "$CONTAINER" -- python3 -m pip install --user --quiet bleak
  RUN="exec distrobox enter -T -n $CONTAINER -- python3 \"$APP\""
else
  . /etc/os-release
  case "${ID:-} ${ID_LIKE:-}" in
    *debian*|*ubuntu*)
      say "Installing dependencies (apt)"
      sudo apt-get update
      sudo apt-get install -y python3-tk python3-venv python3-evdev ;;
    *fedora*|*rhel*)
      say "Installing dependencies (dnf)"
      sudo dnf install -y python3-tkinter python3-evdev ;;
    *arch*)
      say "Installing dependencies (pacman)"
      sudo pacman -S --needed --noconfirm tk python-evdev ;;
    *) die "Unsupported distro. Install Tk and python-evdev yourself, then 'pip install bleak'." ;;
  esac
  say "Setting up a Python environment"
  python3 -m venv --system-site-packages "$APP_DIR/venv"
  "$APP_DIR/venv/bin/pip" install --quiet bleak
  RUN="exec \"$APP_DIR/venv/bin/python\" \"$APP\""
fi

# --- Permission to send key presses (uinput) --------------------------------
RELOGIN=0
if [ ! -w /dev/uinput ]; then
  say "Allowing your user to create a virtual keyboard (needs sudo)"
  echo 'KERNEL=="uinput", SUBSYSTEM=="misc", OPTIONS+="static_node=uinput", TAG+="uaccess"' \
    | sudo tee /etc/udev/rules.d/70-bc2-uinput.rules >/dev/null
  echo uinput | sudo tee /etc/modules-load.d/uinput.conf >/dev/null
  sudo modprobe uinput || true
  sudo udevadm control --reload-rules
  sudo udevadm trigger --name-match=uinput || true
  [ -w /dev/uinput ] || RELOGIN=1
fi

# --- Launcher and menu entry -------------------------------------------------
cat > "$BIN" << LAUNCHER
#!/usr/bin/env bash
$RUN
LAUNCHER
chmod +x "$BIN"

cat > "$DESKTOP" << ENTRY
[Desktop Entry]
Type=Application
Name=BC2 Shifter
Comment=CYCPLUS BC2 virtual shifter for MyWhoosh
Exec=$BIN
Icon=input-gaming
Terminal=false
Categories=Game;Utility;
ENTRY

say "Done. Open \"BC2 Shifter\" from your app menu, or run: bc2-shifter"
if [ "$RELOGIN" -eq 1 ]; then
  echo "Note: log out and back in once so the key-sending permission takes effect."
fi
