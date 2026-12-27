#!/usr/bin/env bash
# Crea un acceso directo que abre PengVIn dentro de su contenedor, y lo abre.
BIN="$HOME/.local/share/PengVIn/current/pengvin"
fin() { echo; echo "$1"; read -rp "Pulsa Intro para cerrar..." _; exit 1; }
[ -x "$BIN" ] || fin "No encuentro PengVIn en $BIN"
command -v distrobox >/dev/null || fin "Ejecuta este archivo desde Konsole normal, fuera de Distrobox."

CAJA=""
for c in $(distrobox list --no-color | awk -F'|' 'NR>1 {gsub(/ /,"",$2); print $2}'); do
  echo "Probando el contenedor $c..."
  distrobox enter "$c" -- "$BIN" --help >/dev/null 2>&1 && { CAJA="$c"; break; }
done
[ -n "$CAJA" ] || fin "Ningún contenedor puede abrir PengVIn. Haz una foto de esta ventana."

mkdir -p "$HOME/.local/share/applications" "$HOME/Desktop"
for f in "$HOME/.local/share/applications/pengvin-contenedor.desktop" "$HOME/Desktop/PengVIn.desktop"; do
  cat > "$f" <<FIN
[Desktop Entry]
Type=Application
Name=PengVIn (parche)
Exec=$(command -v distrobox) enter $CAJA -- $BIN gui
Terminal=false
Categories=Game;
FIN
  chmod +x "$f"
done
echo "Acceso directo creado en el escritorio. Abriendo PengVIn..."
distrobox enter "$CAJA" -- "$BIN" gui || fin "PengVIn se cerró con un error. Haz una foto."
