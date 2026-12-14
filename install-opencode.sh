#!/usr/bin/env bash
# Installa skill, agent e AGENTS.md di MySkills nella config globale di OpenCode.
#
# Uso: ./install-opencode.sh [opzioni]
#
#   --profile NOME   aggiunge le skill di opencode/profiles/NOME.txt
#                    (ripetibile; "core" è sempre incluso)
#   --superpowers    salta le skill già fornite dal plugin Superpowers
#   --copy           copia i file invece di creare symlink
#   --no-agents-md   non installa AGENTS.md globale
#   --force          sovrascrive un AGENTS.md esistente (ne fa un backup .bak)
#   --dry-run        mostra cosa farebbe, senza toccare nulla
#   --uninstall      rimuove solo ciò che questo script ha installato
#   -h, --help       mostra questo aiuto
#
# Destinazione: ${OPENCODE_CONFIG_DIR:-$XDG_CONFIG_HOME/opencode}
# (di default ~/.config/opencode).

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$REPO_DIR/plugins/alex-dev-skills/skills"
OC_SRC="$REPO_DIR/opencode"
DEST="${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}"
MANIFEST="$DEST/.myskills-manifest"

profiles=(core)
superpowers=0
mode="link"
agents_md=1
force=0
dry_run=0
uninstall=0

usage() { sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile)      profiles+=("${2:?--profile richiede un nome}"); shift 2 ;;
    --superpowers)  superpowers=1; shift ;;
    --copy)         mode=copy; shift ;;
    --no-agents-md) agents_md=0; shift ;;
    --force)        force=1; shift ;;
    --dry-run)      dry_run=1; shift ;;
    --uninstall)    uninstall=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    *) echo "Opzione sconosciuta: $1" >&2; usage >&2; exit 2 ;;
  esac
done

run() {
  if [[ $dry_run -eq 1 ]]; then echo "[dry-run] $*"; else "$@"; fi
}

# Legge un file di profilo: una voce per riga, ignora commenti e righe vuote.
read_list() {
  local file="$1"
  [[ -f "$file" ]] || { echo "Profilo non trovato: $file" >&2; exit 1; }
  sed -e 's/#.*//' -e 's/[[:space:]]//g' "$file" | grep -v '^$' || true
}

# Installa $1 in $2 come symlink o copia, e registra $2 nel manifest.
place() {
  local src="$1" dst="$2"
  if [[ -e "$dst" || -L "$dst" ]]; then
    if grep -qxF "$dst" "$MANIFEST" 2>/dev/null; then
      run rm -rf "$dst"
    else
      echo "Salto $dst: esiste già e non è stato installato da questo script." >&2
      return 0
    fi
  fi
  run mkdir -p "$(dirname "$dst")"
  if [[ $mode == link ]]; then run ln -s "$src" "$dst"; else run cp -R "$src" "$dst"; fi
  installed+=("$dst")
}

# Vero se $1 è stato installato da questo script e non è stato modificato a mano.
# AGENTS.md è l'unico file che l'utente tende a personalizzare: se la copia
# installata differisce dal sorgente, non la tocchiamo.
is_ours() {
  local path="$1"
  if [[ -L "$path" ]]; then
    [[ "$(readlink "$path")" == "$REPO_DIR"/* ]]
  elif [[ "$path" == "$DEST/AGENTS.md" ]]; then
    cmp -s "$path" "$OC_SRC/AGENTS.md"
  else
    [[ -e "$path" ]]
  fi
}

do_uninstall() {
  [[ -f "$MANIFEST" ]] || { echo "Niente da rimuovere: $MANIFEST non esiste."; return 0; }
  while IFS= read -r path; do
    [[ -n "$path" ]] || continue
    if is_ours "$path"; then
      run rm -rf "$path"; echo "Rimosso $path"
      if [[ -e "$path.bak" ]]; then run mv "$path.bak" "$path"; echo "Ripristinato $path dal backup"; fi
    elif [[ -e "$path" ]]; then
      echo "Lascio $path: è stato modificato dopo l'installazione." >&2
    fi
  done < "$MANIFEST"
  run rm -f "$MANIFEST"
}

if [[ $uninstall -eq 1 ]]; then do_uninstall; exit 0; fi

for p in "${profiles[@]}"; do
  [[ -f "$OC_SRC/profiles/$p.txt" ]] || { echo "Profilo non trovato: $p (vedi opencode/profiles/)" >&2; exit 1; }
done

# Skill da installare: unione dei profili, meno le sovrapposizioni con Superpowers.
mapfile -t skills < <(for p in "${profiles[@]}"; do read_list "$OC_SRC/profiles/$p.txt"; done | sort -u)
if [[ $superpowers -eq 1 ]]; then
  mapfile -t skip < <(read_list "$OC_SRC/profiles/superpowers-overlap.txt")
  mapfile -t skills < <(printf '%s\n' "${skills[@]}" | grep -vxF -f <(printf '%s\n' "${skip[@]}"))
fi

for s in "${skills[@]}"; do
  [[ -f "$SKILLS_SRC/$s/SKILL.md" ]] || { echo "Skill inesistente: $s" >&2; exit 1; }
done

# Una nuova installazione sostituisce la precedente: rimuove tutto ciò che
# era stato installato, poi reinstalla secondo le opzioni correnti.
installed=()
if [[ -f "$MANIFEST" ]]; then
  while IFS= read -r path; do
    [[ -n "$path" ]] || continue
    if is_ours "$path"; then run rm -rf "$path"; fi
  done < "$MANIFEST"
fi
if [[ $agents_md -eq 0 && ! -e "$DEST/AGENTS.md" && -e "$DEST/AGENTS.md.bak" ]]; then
  run mv "$DEST/AGENTS.md.bak" "$DEST/AGENTS.md"
  echo "Ripristinato il tuo AGENTS.md dal backup"
fi

for s in "${skills[@]}"; do
  place "$SKILLS_SRC/$s" "$DEST/skills/$s"
done

for a in "$OC_SRC"/agents/*.md; do
  place "$a" "$DEST/agents/$(basename "$a")"
done

if [[ $agents_md -eq 1 ]]; then
  target="$DEST/AGENTS.md"
  if [[ ( -e "$target" || -L "$target" ) ]]; then
    if [[ $force -eq 1 ]]; then
      run mv "$target" "$target.bak"
      echo "Backup del tuo AGENTS.md in $target.bak"
      place "$OC_SRC/AGENTS.md" "$target"
    else
      echo "AGENTS.md esiste già in $DEST: non lo tocco (usa --force per sostituirlo)." >&2
    fi
  else
    place "$OC_SRC/AGENTS.md" "$target"
  fi
fi

if [[ $dry_run -eq 0 ]]; then
  printf '%s\n' "${installed[@]}" > "$MANIFEST"
fi

echo "Installate ${#skills[@]} skill e $(find "$OC_SRC/agents" -name '*.md' | wc -l) agent in $DEST (modo: $mode)."
echo "Skill: ${skills[*]}"
echo "Riavvia OpenCode per caricarle."
