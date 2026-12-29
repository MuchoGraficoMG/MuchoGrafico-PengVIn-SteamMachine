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
TITULO="PengVIn App Nightly"

# Pantalla principal al estilo SteamOS (página local; si no se puede, menú clásico)
if [ -z "${1:-}" ] && command -v python3 >/dev/null; then
  python3 - "$YO" <<'PY' && exit 0
import http.server, os, secrets, subprocess, sys, threading, webbrowser
yo, clave = sys.argv[1], secrets.token_urlsafe(16)
PAGINA = """<!doctype html><html lang="es"><meta charset="utf-8"><title>PengVIn Nightly</title><style>
body{margin:0;min-height:100vh;background:radial-gradient(120% 80% at 50% 0,#23344a,#0e141b 70%);color:#dcdedf;
font:18px "Motiva Sans","Noto Sans",sans-serif;display:grid;place-content:center;padding:4vw}
h1{font-size:2.6rem;margin:0;color:#fff}p{color:#8b929a;margin:.4em 0 2rem}
main{display:flex;gap:20px;flex-wrap:wrap}
button{width:250px;height:260px;text-align:left;padding:24px;border:0;border-radius:6px;background:#23262e;color:#dcdedf;
font:inherit;cursor:pointer;display:flex;flex-direction:column;justify-content:flex-end;transition:transform .12s}
button b{font-size:1.5rem;color:#fff;margin-bottom:8px}button i{font-style:normal;font-size:3.6rem;margin-bottom:auto}
button:hover,button:focus-visible{background:#1a9fff;color:#fff;transform:scale(1.04);outline:3px solid #fff}
footer{margin-top:2rem;color:#8b929a;font-size:.85rem}
@media (prefers-reduced-motion:reduce){button{transition:none}}</style>
<div><h1>PengVIn App Nightly</h1><p>Para Steam Machine, con ajuste para su gráfica y LAVD</p><main>
<button data-a="instalar" autofocus><i>⬇️</i><b>Instalar</b>Primera vez en esta máquina</button>
<button data-a="actualizar"><i>🔄</i><b>Actualizar</b>Última versión, sin perder el ajuste</button>
<button data-a="desinstalar"><i>🗑️</i><b>Desinstalar</b>Envía PengVIn a la papelera</button></main>
<footer id="estado">Proyecto no oficial y experimental. No incluye el juego.</footer></div>
<script>
const b=[...document.querySelectorAll('button')];
b.forEach(x=>x.onclick=async()=>{b.forEach(y=>y.disabled=true);
const r=await fetch('/'+x.dataset.a+'?t=CLAVE',{method:'POST'});
estado.textContent=r.ok?'Sigue en la ventana que se ha abierto. Ya puedes cerrar esta pestaña.':'No se pudo abrir.';});
onkeydown=e=>{const d={ArrowRight:1,ArrowLeft:-1}[e.key];if(d)b[(b.indexOf(document.activeElement)+d+3)%3].focus()};
</script></html>""".replace("CLAVE", clave)

class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def enviar(self, codigo, texto=""):
        self.send_response(codigo)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(texto.encode())
    def do_GET(self):
        self.enviar(200, PAGINA) if self.path == "/?t=" + clave else self.enviar(403)
    def do_POST(self):
        accion, _, t = self.path[1:].partition("?t=")
        if t != clave or accion not in ("instalar", "actualizar", "desinstalar"):
            return self.enviar(403)
        subprocess.Popen(["konsole", "-e", "bash", yo, accion], start_new_session=True)
        self.enviar(200)
        threading.Thread(target=self.server.shutdown).start()

s = http.server.HTTPServer(("127.0.0.1", 0), H)
if not webbrowser.open(f"http://127.0.0.1:{s.server_port}/?t={clave}"):
    sys.exit(1)
reloj = threading.Timer(900, s.shutdown); reloj.daemon = True; reloj.start()
s.serve_forever()
PY
fi

# Sin ventana de texto (doble clic): se abre una para ver el progreso
if [ ! -t 0 ] && [ -z "${PENGVIN_APP:-}" ] && command -v konsole >/dev/null; then
  PENGVIN_APP=1 exec konsole -e bash "$YO" "$@"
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

# Usa el instalador oficial: si la red de Radicle falla, descarga por web y comprueba la firma
oficial() {
  local tmp servidor ok=0
  tmp="$(mktemp -d)"
  for servidor in iris.radicle.network seed.radicle.garden seed.pipapo.org; do
    git clone -q --depth 1 "https://$servidor/${RID#rad:}.git" "$tmp/$servidor" && { ok=1; break; }
  done
  [ "$ok" = 1 ] || fin "Ningún servidor responde. Prueba más tarde o con otra red."
  bash "$tmp/$servidor/install.sh" --update --installer || fin "Falló el instalador de PengVIn."
  paso "Cambiando a la versión nightly"
  if ! bash "$tmp/$servidor/install.sh" --update --unstable; then
    pregunta "No se pudo descargar la nightly (necesita la red de Radicle).\n¿Continuar con la versión estable?" || exit 1
  fi
  rm -rf -- "$tmp"
}

# Copia el código ya verificado de la versión recién instalada, para añadirle el ajuste
tomar_codigo() {
  local commit r
  commit="$(basename "$(readlink -f "$DATOS/PengVIn/current")")"; commit="${commit%%-*}"
  DIR="$HOME/PengVIn-parche-$(date +%Y%m%d-%H%M%S)"
  for r in "$DATOS"/PengVIn/staging/source "$DATOS"/PengVIn/build "$DATOS"/PengVIn/src "$DATOS"/PengVIn/source; do
    git -C "$r" cat-file -e "$commit^{commit}" 2>/dev/null || continue
    git clone -q --no-checkout "$r" "$DIR" && git -C "$DIR" checkout -q "$commit" && return 0
  done
  fin "PengVIn se ha instalado, pero no encuentro su código para añadir el ajuste."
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
unset LD_PRELOAD
MODO="${1:-gui}"
if [ "$MODO" = gui ] && ! rad node status 2>/dev/null | grep -qi 'is running'; then
  if ! rad node start </dev/null >/dev/null 2>&1; then
    clave="$(kdialog --title PengVIn --password "Contraseña de Radicle (para poder actualizar)")" &&
      { RAD_PASSPHRASE="$clave" rad node start >/dev/null 2>&1 || kdialog --error "No se pudo arrancar Radicle. PengVIn se abrirá, pero no podrá actualizarse."; }
  fi
fi
[ -z "$CAJA" ] && exec "$BIN" "$MODO"
exec distrobox enter "$CAJA" -- env "PATH=$HOME/.radicle/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin" "$BIN" "$MODO"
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

enviar_steam() {   # $1 = acceso, $2 = nombre
  if command -v steamos-add-to-steam >/dev/null && steamos-add-to-steam "$1"; then
    aviso "$2 enviado a Steam."
  else
    aviso "No pude añadir $2. Hazlo desde Steam: Juegos > Añadir un juego que no es de Steam."
  fi
}

a_steam() {
  local juego="$DATOS/applications/pengvin-gtavi.desktop"
  if pregunta "¿Añadir el launcher de PengVIn a Steam?\n(Di No si ya lo tienes.)"; then enviar_steam "$ACCESO" "PengVIn"; fi
  printf '[Desktop Entry]\nType=Application\nName=GTA VI\nExec=%s run\nTerminal=false\nCategories=Game;\n' "$DATOS/PengVIn/abrir.sh" > "$juego"
  chmod +x "$juego"
  if pregunta "¿Añadir también GTA VI a Steam?\n(Di No si ya lo tienes.)\n\nAntes de jugar, abre PengVIn una vez y elige la carpeta del juego."; then enviar_steam "$juego" "GTA VI"; fi
}

instalar() {
  local nuevo="$1"
  [ "$nuevo" = 1 ] || [ -x "$BIN" ] || fin "PengVIn no está instalado. Elige Instalar."
  command -v steamosctl >/dev/null && steamosctl set-cpu-scheduler lavd
  preparar_rad
  paso "Instalando la última versión de PengVIn"
  oficial
  tomar_codigo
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
opcion="${1:-}"
[ -n "$opcion" ] || opcion=$(kdialog --title "$TITULO" --menu "¿Qué quieres hacer?" \
  instalar "Instalar PengVIn" actualizar "Actualizar PengVIn" desinstalar "Desinstalar PengVIn") || exit 0
case "$opcion" in
  instalar) instalar 1 ;;
  actualizar) instalar 0 ;;
  desinstalar) desinstalar ;;
esac
