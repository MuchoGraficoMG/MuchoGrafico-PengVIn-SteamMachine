#!/usr/bin/env bash
# Aplica el parche 9478b85 (reconoce la GPU de la Steam Machine) a PengVIn y lo compila.
# No descarga ni toca archivos del juego. No está probado en una Steam Machine.

export PATH="$HOME/.cargo/bin:$HOME/.radicle/bin:$PATH"
YO="$(readlink -f "$0")"

fin() { echo; echo "$1"; read -rp "Pulsa Intro para cerrar..." _; exit "${2:-1}"; }
paso() { echo; echo "=== $1 ==="; }
prueba='export PATH="$HOME/.cargo/bin:$PATH"; command -v cargo && command -v cc && command -v git'

# Paso previo (fuera del contenedor): planificador LAVD
if [ "${1:-}" != "--dentro" ]; then
  if command -v steamosctl >/dev/null; then
    paso "Activando LAVD (antes tenías: $(steamosctl get-cpu-scheduler 2>/dev/null))"
    steamosctl set-cpu-scheduler lavd || echo "No se pudo activar LAVD; sigo."
  fi
  # Si aquí no se puede compilar, busca un contenedor de Distrobox que sí pueda
  if ! bash -c "$prueba" >/dev/null 2>&1; then
    command -v distrobox >/dev/null || fin "No encuentro las herramientas de compilación. No he cambiado PengVIn."
    for caja in $(distrobox list --no-color | awk -F'|' 'NR>1 {gsub(/ /,"",$2); print $2}'); do
      if distrobox enter "$caja" -- bash -c "$prueba" >/dev/null 2>&1; then
        exec distrobox enter "$caja" -- bash "$YO" --dentro
      fi
    done
    fin "Ningún contenedor tiene las herramientas. No he cambiado PengVIn."
  fi
fi

paso "Buscando el PengVIn ya descargado"
CARPETA=""
for d in $(ls -dt "$HOME"/PengVIn-parche-* "$HOME"/PengVIn-base-* "$HOME"/PengVIn "${XDG_DATA_HOME:-$HOME/.local/share}"/PengVIn/src 2>/dev/null); do
  [ -f "$d/crates/pengvin-vk/src/vk/host.rs" ] && { CARPETA="$d"; break; }
done
[ -n "$CARPETA" ] || fin "No encuentro el código de PengVIn. Usa antes pengvin-todo-en-uno.sh."
cd "$CARPETA" || fin "No puedo entrar en $CARPETA."
echo "$CARPETA"

paso "Añadiendo la gráfica de la Steam Machine (0x7481)"
FICHERO="crates/pengvin-vk/src/vk/host.rs"
YA='matches!(device, 0x744c | 0x747e | 0x7480 | 0x7481 | 0x7483)'
ANTES='matches!(device, 0x744c | 0x747e | 0x7480 | 0x7483)'
if grep -qF "$YA" "$FICHERO"; then
  echo "El cambio ya estaba puesto."
elif grep -qF "$ANTES" "$FICHERO"; then
  sed -i 's/0x747e | 0x7480 | 0x7483)/0x747e | 0x7480 | 0x7481 | 0x7483)/' "$FICHERO"
  grep -qF "$YA" "$FICHERO" || fin "No se pudo aplicar el cambio. PengVIn sigue como estaba."
  echo "Cambio aplicado."
else
  fin "Esta versión de PengVIn ha cambiado y el ajuste no encaja. PengVIn sigue como estaba."
fi

paso "Compilando (tarda un buen rato)"
cargo build --release --locked -p pengvin || fin "Falló la compilación. PengVIn sigue como estaba."

paso "Instalando"
./target/release/pengvin install || fin "Falló la instalación."

fin "Listo. Abre PengVIn y elige FSR 4 con el modelo INT8." 0
