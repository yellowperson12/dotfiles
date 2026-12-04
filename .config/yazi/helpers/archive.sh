#!/usr/bin/env bash
set -Eeuo pipefail
(($#)) || { echo 'Nenhum arquivo selecionado.'; exit 1; }
read -r -p 'Nome do novo arquivo (ex: backup.zip ou backup.7z): ' name || exit 0
[[ -n $name && $name != */* && $name != -* ]] || { echo 'Use um nome simples, sem diretorio.'; exit 1; }
case $name in *.zip) kind=zip;; *.7z) kind=7z;; *) echo 'Use .zip ou .7z'; exit 1;; esac
[[ ! -e $name && ! -L $name ]] || { echo 'Arquivo ja existe; nada alterado.'; exit 1; }
# Compactar em diretorio temporario externo ao diretorio atual; publicar sem sobrescrever.
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
7z a -t"$kind" -mx=3 -- "$tmp/$name" "$@"
# mv -n nao sinaliza colisao em algumas versoes: testar se origem continua presente.
mv -nT -- "$tmp/$name" "./$name"
[[ ! -e $tmp/$name ]] || { echo 'Colisao de nome; arquivo existente preservado.'; exit 1; }
printf 'Criado: %s\n' "$name"
read -r -p 'Enter para voltar...' _ || :
