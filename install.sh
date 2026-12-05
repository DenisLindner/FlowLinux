#!/usr/bin/env bash
# Instala o FlowLinux: cria o ambiente Python, atalho no menu e início automático.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"

python3 -m venv --system-site-packages "$DIR/.venv"   # usa o GTK (python3-gi) do sistema
"$DIR/.venv/bin/pip" install -q --upgrade pip
"$DIR/.venv/bin/pip" install -q -r "$DIR/requirements.txt"
"$DIR/.venv/bin/pip" install -q --no-deps pynput   # sem evdev (só usado no Wayland)

DESKTOP="[Desktop Entry]
Type=Application
Name=FlowLinux
Comment=Ditado por voz com IA
Exec=$DIR/.venv/bin/python $DIR/flow.py
Icon=audio-input-microphone
Terminal=false
Categories=Utility;Accessibility;
X-GNOME-Autostart-enabled=true"

mkdir -p ~/.local/share/applications ~/.config/autostart
echo "$DESKTOP" > ~/.local/share/applications/flowlinux.desktop
echo "$DESKTOP" > ~/.config/autostart/flowlinux.desktop

echo "Pronto! Coloque sua chave da Groq em ~/.config/flowlinux/config.json"
echo "(o arquivo é criado na primeira execução) e abra 'FlowLinux' pelo menu."
