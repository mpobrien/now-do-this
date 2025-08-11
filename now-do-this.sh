#!/usr/bin/env bash
set -euo pipefail

FILE="${HOME}/.local/nowdothis.txt"

mkdir -p "${HOME}/.local"
touch "$FILE"

center_print() {
  local text="$1"
  local rows cols row col textlen
  rows=$(tput lines)
  cols=$(tput cols)
  # crude width; works for simple ASCII
  textlen=${#text}
  (( textlen > cols )) && textlen=$cols
  row=$(( rows / 2 ))
  col=$(( (cols - textlen) / 2 ))
  (( col < 0 )) && col=0

  tput clear
  tput cup "$row" "$col"
  printf "%.*s" "$cols" "$text"
  tput cup $((rows-2)) 0
  printf 'Type exactly "done!" and press Enter to continue...\n'
  tput cup $((rows-1)) 0
  printf "> "
}

cleanup() {
  tput cnorm 2>/dev/null || true
  echo
}
trap cleanup EXIT INT TERM

tput civis 2>/dev/null || true

while :; do
  # Stop when file has no lines (or only empty trailing newline)
  if ! IFS= read -r first < "$FILE"; then
    tput clear
    echo "All done! List is empty."
    break
  fi

  center_print "$first"

  # Wait for the user to confirm it's done
  while :; do
    read -r input
    if [[ "$input" == "done!" ]]; then
      break
    fi
    # re-prompt without clearing the centered line
    tput cuu1; tput el
    printf 'Type exactly "done!" and press Enter to continue...\n'
    printf "> "
  done

  # Remove the first line in a portable way
  tmp=$(mktemp)
  # If file has only one line, tail -n +2 yields empty file (good)
  tail -n +2 "$FILE" > "$tmp" || true
  mv "$tmp" "$FILE"
done
echo "Nice work."
