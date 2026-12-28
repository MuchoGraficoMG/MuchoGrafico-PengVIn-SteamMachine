#!/usr/bin/env bash
# PengVIn App: instalar, actualizar y desinstalar PengVIn en Steam Machine.
# No incluye ni descarga el juego.

YO="$(readlink -f "$0")"
# Menos tareas a la vez: la compilación gasta menos memoria
export CARGO_BUILD_JOBS=3
export PATH="$HOME/.cargo/bin:$HOME/.radicle/bin:$PATH"
DATOS="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN="$DATOS/PengVIn/current/pengvin"
ESCRITORIO="$(xdg-user-dir DESKTOP 2>/dev/null)"; ESCRITORIO="${ESCRITORIO:-$HOME/Desktop}"
ACCESO="$DATOS/applications/pengvin-contenedor.desktop"
SEMILLA="z6MkoD4tKh4U8QKLQi5c91QMrAPJNVKsXEmfXEWHnZN5YenP"
RID="rad:z2K8fticzSEZb5PF9YDFk2GHY3V3b"
HOST="crates/pengvin-vk/src/vk/host.rs"
TITULO="PengVIn App"

# Al abrir con doble clic no hay ventana de texto: se abre una para ver el progreso
if [ ! -t 0 ] && [ -z "${PENGVIN_APP:-}" ] && command -v konsole >/dev/null; then
  PENGVIN_APP=1 exec konsole -e bash "$YO"
fi

aviso() { kdialog --title "$TITULO" --msgbox "$1"; }
pregunta() { kdialog --title "$TITULO" --yesno "$1"; }
fin() { echo; echo "$1"; kdialog --title "$TITULO" --error "$1\n\nHaz una foto de la ventana de texto si necesitas ayuda."; exit 1; }
paso() { echo; echo "=== $1 ==="; }

conectar() {
  rad node start || echo "El nodo no arrancó o ya estaba en marcha."
  rad node connect --timeout 30s "$SEMILLA@hkm0b4ywrts.sn.mynetname.net:8776" || echo "No pude conectar; sigo intentando."
  # Servidores públicos de Radicle, por si el del autor no responde
  rad node connect --timeout 20s z6MkrLMMsiPWUcNPHcRajuMi9mDfYckSoJyPwwnknocNYPm7@iris.radicle.network:8776 || true
  rad node connect --timeout 20s z6Mkmqogy2qEM2ummccUthFEaaHvyYmYBYh3dbe9W4ebScxo@rosa.radicle.network:8776 || true
}

preparar_rad() {
  if ! command -v rad >/dev/null || ! command -v radicle-node >/dev/null; then
    paso "Instalando Radicle"
    curl -sSfL https://radicle.dev/install | sh || fin "Falló la instalación de Radicle."
    hash -r
  fi
  if ! rad self >/dev/null 2>&1; then
    paso "Crea tu identidad de Radicle (apodo y contraseña)"
    rad auth || fin "No se pudo crear la identidad."
  fi
  conectar
}

descargar() {
  local base="$HOME/PengVIn-parche-$(date +%Y%m%d-%H%M%S)" origen i
  for i in 1 2 3; do
    DIR="$base-$i"
    origen=(); [ "$i" = 1 ] && origen=(--seed "$SEMILLA")
    rad clone "${origen[@]}" --scope followed --timeout 90s --signed-refs-feature-level parent "$RID" "$DIR" && return 0
    echo "Intento $i fallido."; rad node stop; conectar
  done
  # Último recurso: descarga por web (HTTPS) desde un servidor público
  for origen in iris.radicle.network oak.radicle.garden rosa.radicle.network; do
    DIR="$base-web-$origen"
    echo "Probando la descarga web desde $origen..."
    git clone "https://$origen/${RID#rad:}.git" "$DIR" && return 0
  done
  fin "No se pudo descargar PengVIn. Prueba más tarde o con otra red."
}

ajustar() {
  paso "Añadiendo la gráfica de la Steam Machine"
  if grep -q '0x7481' "$DIR/$HOST" 2>/dev/null; then echo "Ya está incluida."; return; fi
  sed -i 's/0x747e | 0x7480 | 0x7483)/0x747e | 0x7480 | 0x7481 | 0x7483)/' "$DIR/$HOST"
  grep -q '0x7481' "$DIR/$HOST" 2>/dev/null && { echo "Cambio aplicado."; return; }
  pregunta "El ajuste no encaja con esta versión de PengVIn.\n¿Instalarla SIN el ajuste?" || exit 0
}

# Compila e instala; si aquí no hay herramientas, lo hace dentro de Distrobox
compilar() {
  paso "Compilando e instalando (tarda un buen rato)"
  local orden='export PATH="$HOME/.cargo/bin:$PATH"; export CARGO_BUILD_JOBS=3; cd "$1" && cargo build --release --locked -p pengvin && ./target/release/pengvin install'
  local prueba='export PATH="$HOME/.cargo/bin:$PATH"; command -v cargo && command -v cc && command -v git' c
  if bash -c "$prueba" >/dev/null 2>&1; then
    bash -c "$orden" _ "$DIR" || fin "Falló la compilación."; return
  fi
  for c in $(distrobox list --no-color | awk -F'|' 'NR>1 {gsub(/ /,"",$2); print $2}'); do
    if distrobox enter "$c" -- bash -c "$prueba" >/dev/null 2>&1; then
      distrobox enter "$c" -- bash -c "$orden" _ "$DIR" || fin "Falló la compilación."; return
    fi
  done
  fin "No encuentro las herramientas de compilación."
}

# Lanzador que arranca Radicle antes de abrir PengVIn, para que pueda actualizarse
crear_lanzador() {   # $1 = contenedor (vacío si no hace falta)
  local L="$DATOS/PengVIn/abrir.sh"
  {
    echo '#!/usr/bin/env bash'
    printf 'CAJA=%q\nBIN=%q\n' "$1" "$BIN"
    cat <<'FIN'
export PATH="$HOME/.radicle/bin:$HOME/.cargo/bin:$PATH"
if ! rad node status 2>/dev/null | grep -qi 'is running'; then
  if ! rad node start </dev/null >/dev/null 2>&1; then
    clave="$(kdialog --title PengVIn --password "Contraseña de Radicle (para poder actualizar)")" &&
      { RAD_PASSPHRASE="$clave" rad node start >/dev/null 2>&1 || kdialog --error "No se pudo arrancar Radicle. PengVIn se abrirá, pero no podrá actualizarse."; }
  fi
fi
[ -z "$CAJA" ] && exec "$BIN" gui
exec distrobox enter "$CAJA" -- env "PATH=$HOME/.radicle/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin" "$BIN" gui
FIN
  } > "$L"
  chmod +x "$L"
  mkdir -p "$DATOS/applications" "$ESCRITORIO"
  printf '[Desktop Entry]\nType=Application\nName=PengVIn (parche)\nExec=%s\nTerminal=false\nCategories=Game;\n' "$L" > "$ACCESO"
  cp "$ACCESO" "$ESCRITORIO/PengVIn.desktop"
  chmod +x "$ACCESO" "$ESCRITORIO/PengVIn.desktop"
}

crear_acceso() {
  local c caja=""
  if ! "$BIN" --help >/dev/null 2>&1; then
    for c in $(distrobox list --no-color | awk -F'|' 'NR>1 {gsub(/ /,"",$2); print $2}'); do
      distrobox enter "$c" -- "$BIN" --help >/dev/null 2>&1 && { caja="$c"; break; }
    done
    [ -n "$caja" ] || fin "PengVIn está instalado, pero no consigo abrirlo."
  fi
  crear_lanzador "$caja"
}

limpiar_antiguas() {
  local d
  for d in "$HOME"/PengVIn-base-20* "$HOME"/PengVIn-parche-20*; do
    [ -d "$d" ] && [ ! -L "$d" ] && [ "$d" != "$DIR" ] && rm -rf -- "$d"
  done
}

a_steam() {
  pregunta "¿Quieres añadir PengVIn a Steam para abrirlo desde el modo juego?\n\n(Si ya lo añadiste antes, di que No para no duplicarlo.)" || return 0
  if command -v steamos-add-to-steam >/dev/null && steamos-add-to-steam "$ACCESO"; then
    aviso "Enviado a Steam. Búscalo en la biblioteca, en juegos que no son de Steam."
  else
    aviso "No pude añadirlo. Hazlo en Steam: Juegos > Añadir un juego que no es de Steam > PengVIn (parche)."
  fi
}

instalar() {
  local nuevo="$1"
  [ "$nuevo" = 1 ] || [ -x "$BIN" ] || fin "PengVIn no está instalado. Elige Instalar."
  command -v steamosctl >/dev/null && steamosctl set-cpu-scheduler lavd
  preparar_rad
  paso "Descargando la última versión de PengVIn"
  descargar
  if [ ! -x "$BIN" ]; then
    paso "Primera instalación (si se abre PengVIn, ciérralo para seguir)"
    "$DIR/install.sh" || fin "Falló el instalador de PengVIn."
  fi
  ajustar
  compilar
  crear_acceso
  limpiar_antiguas
  a_steam
  aviso "Listo.\n\nAbre PengVIn desde el escritorio y elige FSR 4 con el modelo INT8."
}

desinstalar() {
  pregunta "Se enviarán a la papelera PengVIn, sus ajustes, los datos que guarde (puede incluir partidas), sus accesos directos y las copias descargadas.\n\nLa carpeta del juego, Radicle y Distrobox no se tocan.\n\n¿Continuar?" || return 0
  local d fallo=0
  for d in "$DATOS/PengVIn" "$HOME/.config/PengVIn" "$HOME/.cache/PengVIn" \
           "$HOME"/PengVIn-base-20* "$HOME"/PengVIn-parche-20* \
           "$DATOS"/applications/*[Pp]eng[Vv][Ii]n*.desktop "$ESCRITORIO"/*[Pp]eng[Vv][Ii]n.desktop; do
    [ -e "$d" ] || continue
    echo "A la papelera: $d"
    kioclient move "$d" trash:/ 2>/dev/null || gio trash "$d" || fallo=1
  done
  command -v steamosctl >/dev/null && steamosctl set-cpu-scheduler none
  [ "$fallo" = 0 ] || fin "Algunas cosas no se pudieron borrar."
  aviso "PengVIn desinstalado.\n\nSi lo añadiste a Steam, quítalo desde tu biblioteca. Vacía la papelera para liberar espacio."
}

command -v kdialog >/dev/null || { echo "Falta kdialog: usa el modo escritorio de SteamOS."; exit 1; }
opcion=$(kdialog --title "$TITULO" --menu "¿Qué quieres hacer?" \
  instalar "Instalar PengVIn" actualizar "Actualizar PengVIn" desinstalar "Desinstalar PengVIn") || exit 0
case "$opcion" in
  instalar) instalar 1 ;;
  actualizar) instalar 0 ;;
  desinstalar) desinstalar ;;
esac
