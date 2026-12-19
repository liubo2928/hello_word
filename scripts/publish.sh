#!/usr/bin/env bash
# Called on the server with an existing, dedicated demo directory.
set -euo pipefail
cd -- "${2:?missing demo directory}"
case "$1" in
  install)
    tmp=$(mktemp .hello-world.XXXXXX)
    trap 'rm -f -- "$tmp"' EXIT
    printf '%s' "$3" | base64 -d > "$tmp"
    chmod 644 "$tmp"
    if [[ -f index.html ]]; then
      cp -p -- index.html .hello-world.previous
    else
      rm -f -- .hello-world.previous
    fi
    mv -f -- "$tmp" index.html
    ;;
  rollback)
    if [[ -f .hello-world.previous ]]; then
      mv -f -- .hello-world.previous index.html
    else
      rm -f -- index.html
    fi
    ;;
  *) exit 2 ;;
esac
