#!/usr/bin/env bash
# Aplica el parche 9478b85 (reconoce la GPU de la Steam Machine) a PengVIn y lo compila.
# No descarga ni toca archivos del juego. No está probado en una Steam Machine.

export PATH="$HOME/.cargo/bin:$HOME/.radicle/bin:$PATH"
YO="$(readlink -f "$0")"

fin() { echo; echo "$1"; read -rp "Pulsa Intro para cerrar..." _; exit "${2:-1}"; }
paso() { echo; echo "=== $1 ==="; }
prueba='export PATH="$HOME/.cargo/bin:$PATH"; command -v cargo && command -v cc && command -v git'

# Instalación desde cero con el instalador oficial, si PengVIn aún no está
CLONAR="rad clone --seed z6MkoD4tKh4U8QKLQi5c91QMrAPJNVKsXEmfXEWHnZN5YenP --scope followed --timeout 90s --signed-refs-feature-level parent rad:z2K8fticzSEZb5PF9YDFk2GHY3V3b"

preparar_rad() {
  if ! command -v rad >/dev/null; then
    paso "Instalando Radicle (desde radicle.dev)"
    curl -sSfL https://radicle.dev/install | sh || fin "Falló la instalación de Radicle."
  fi
  if ! rad self >/dev/null 2>&1; then
    paso "Crea tu identidad de Radicle (un apodo y una contraseña que recuerdes)"
    rad auth || fin "No se pudo crear la identidad."
  fi
  rad node start || echo "Aviso: el nodo no arrancó o ya estaba en marcha."
}

if [ "${1:-}" != "--dentro" ] && [ ! -e "${XDG_DATA_HOME:-$HOME/.local/share}/PengVIn/current/pengvin" ]; then
  preparar_rad
  BASE="$HOME/PengVIn-base-$(date +%Y%m%d-%H%M%S)"
  paso "Descargando PengVIn"
  $CLONAR "$BASE" || fin "Falló la descarga."
  paso "Instalando PengVIn (tarda; si al acabar se abre PengVIn, ciérralo para seguir)"
  "$BASE/install.sh" || fin "Falló el instalador de PengVIn. Haz una foto del error."
fi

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

preparar_rad

CARPETA="$HOME/PengVIn-parche-$(date +%Y%m%d-%H%M%S)"
paso "Descargando PengVIn"
$CLONAR "$CARPETA" || fin "Falló la descarga."
cd "$CARPETA" || fin "No encuentro la carpeta descargada."

paso "Añadiendo el parche"
PRINCIPAL="$(git rev-parse --abbrev-ref HEAD)"
rad patch checkout b1dd026 || fin "No se pudo descargar el parche."
git switch "$PRINCIPAL" || fin "No se pudo volver a la versión principal."
git cherry-pick -n 9478b85 || fin "El parche no encaja con la versión actual. PengVIn sigue como estaba."

paso "Compilando (tarda un buen rato)"
cargo build --release --locked -p pengvin || fin "Falló la compilación. PengVIn sigue como estaba."

paso "Instalando"
./target/release/pengvin install || fin "Falló la instalación."

fin "Listo. Abre PengVIn y elige FSR 4 con el modelo INT8." 0
