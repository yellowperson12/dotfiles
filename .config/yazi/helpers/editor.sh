#!/usr/bin/env bash
set -u
(($#)) || exit 0
printf 'Editor para %d arquivo(s):\n1) Neovim\n2) Emacs (terminal)\n3) Emacs (grafico)\nEnter) Cancelar\n' "$#"
IFS= read -r -p 'Escolha: ' choice || exit 0
case $choice in
    1) exec nvim -- "$@" ;;
    2) exec emacs -nw -- "$@" ;;
    3) nohup emacs -- "$@" </dev/null >/dev/null 2>&1 & disown ;;
    *) exit 0 ;;
esac
