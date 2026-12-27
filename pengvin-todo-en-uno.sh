#!/usr/bin/env bash
# Aplica el parche 9478b85 (reconoce la GPU de la Steam Machine) a PengVIn y lo compila.
# No descarga ni toca archivos del juego. No está probado en una Steam Machine.

export PATH="$HOME/.cargo/bin:$HOME/.radicle/bin:$PATH"
YO="$(readlink -f "$0")"

fin() { echo; echo "$1"; read -rp "Pulsa Intro para cerrar..." _; exit "${2:-1}"; }
paso() { echo; echo "=== $1 ==="; }
prueba='export PATH="$HOME/.cargo/bin:$PATH"; command -v cargo && command -v cc && command -v git'

SEMILLA="z6MkoD4tKh4U8QKLQi5c91QMrAPJNVKsXEmfXEWHnZN5YenP"

conectar() {
  rad node start || echo "Aviso: el nodo no arrancó o ya estaba en marcha."
  rad node connect --timeout 30s "$SEMILLA@hkm0b4ywrts.sn.mynetname.net:8776" || echo "Aviso: no pude conectar con el servidor; sigo intentando."
}

preparar_rad() {
  if ! command -v rad >/dev/null || ! command -v radicle-node >/dev/null; then
    paso "Instalando o reparando Radicle (desde radicle.dev)"
    curl -sSfL https://radicle.dev/install | sh || fin "Falló la instalación de Radicle."
    hash -r
    command -v radicle-node >/dev/null || fin "Radicle se instaló incompleto: falta radicle-node."
  fi
  if ! rad self >/dev/null 2>&1; then
    paso "Crea tu identidad de Radicle (un apodo y una contraseña que recuerdes)"
    rad auth || fin "No se pudo crear la identidad."
  fi
  conectar
}

# Descarga PengVIn con hasta 3 intentos; deja la carpeta en $CLONADO
clonar() {
  for intento in 1 2 3; do
    CLONADO="$1-$intento"
    # Primer intento con el servidor del autor; los siguientes, con cualquiera de la red
    ORIGEN=(); [ "$intento" = 1 ] && ORIGEN=(--seed "$SEMILLA")
    rad clone "${ORIGEN[@]}" --scope followed --timeout 90s --signed-refs-feature-level parent \
      rad:z2K8fticzSEZb5PF9YDFk2GHY3V3b "$CLONADO" && return 0
    echo "Intento $intento fallido. Reinicio el nodo..."
    rad node stop; conectar
  done
  fin "No se pudo descargar PengVIn tras 3 intentos. El servidor puede estar caído: prueba más tarde."
}

# Instalación desde cero con el instalador oficial, si PengVIn aún no está
if [ "${1:-}" != "--dentro" ] && [ ! -e "${XDG_DATA_HOME:-$HOME/.local/share}/PengVIn/current/pengvin" ]; then
  preparar_rad
  BASE="$HOME/PengVIn-base-$(date +%Y%m%d-%H%M%S)"
  paso "Descargando PengVIn"
  clonar "$BASE"; BASE="$CLONADO"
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
clonar "$CARPETA"; CARPETA="$CLONADO"
cd "$CARPETA" || fin "No encuentro la carpeta descargada."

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
