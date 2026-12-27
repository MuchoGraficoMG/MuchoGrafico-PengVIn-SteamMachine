#!/usr/bin/env bash
# Elimina DEFINITIVAMENTE los restos de PengVIn. No busca ni toca el juego.
shopt -s nullglob
TITULO="Limpieza total de PengVIn"
YO="$(readlink -f "$0")"
aviso() { kdialog --title "$TITULO" --msgbox "$1"; }
command -v kdialog >/dev/null || { echo "Usa el modo escritorio de SteamOS."; exit 1; }

items=()
add() { items+=("$1" "$2" "$3"); }   # clave, texto, on/off

# Todo lo que tenga "pengvin" en el nombre (incluida la papelera)
while IFS= read -r -d '' d; do
  [ "$d" = "$YO" ] || add "$d" "${d/#$HOME/\~}" on
done < <(find "$HOME" -maxdepth 6 \( -path "$HOME/.local/share/Steam" -o -path "$HOME/.local/share/containers" \) -prune \
         -o -iname '*pengvin*' -print0 -prune 2>/dev/null)

[ -e "$HOME/.radicle" ] && add "$HOME/.radicle" "Radicle y tu identidad" on
[ -e "$HOME/.cargo" ] && add "$HOME/.cargo" "Rust: Cargo (desmarcado: puede usarlo otro programa)" off
[ -e "$HOME/.rustup" ] && add "$HOME/.rustup" "Rust: herramientas (desmarcado: puede usarlo otro programa)" off
if command -v distrobox >/dev/null; then
  for c in $(distrobox list --no-color | awk -F'|' 'NR>1 {gsub(/ /,"",$2); print $2}'); do
    estado=off; [[ "${c,,}" == *pengvin* ]] && estado=on
    add "caja:$c" "Contenedor Distrobox: $c" "$estado"
  done
fi

[ ${#items[@]} -gt 0 ] || { aviso "No queda ningún resto."; exit 0; }
sel="$(kdialog --title "$TITULO" --geometry 800x600 --separate-output --checklist \
  "Desmarca lo que quieras CONSERVAR (por ejemplo, tus vídeos o proyectos):" "${items[@]}")" || exit 0
[ -n "$sel" ] || exit 0
kdialog --title "$TITULO" --warningyesno "Se borrará para SIEMPRE, sin pasar por la papelera (partidas incluidas):\n\n$sel\n\n¿Continuar?" || exit 0

"$HOME/.radicle/bin/rad" node stop >/dev/null 2>&1
command -v steamosctl >/dev/null && steamosctl set-cpu-scheduler none
fallos=""
while IFS= read -r d; do
  case "$d" in
    caja:*) distrobox rm --force "${d#caja:}" || fallos+="$d\n" ;;
    "$HOME"/?*) rm -rf -- "$d" || fallos+="$d\n" ;;
  esac
done <<< "$sel"
[ -z "$fallos" ] || { aviso "No se pudo borrar:\n$fallos"; exit 1; }
aviso "Limpieza terminada.\n\nSi PengVIn sigue en Steam, quítalo desde la biblioteca."
