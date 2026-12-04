#!/usr/bin/env bash
set -u
(($#)) && [[ -e $1 || -L $1 ]] || exit 0
p=$1
printf '\n=== Informacoes do arquivo ===\n'
stat -- "$p"
mime=$(file -bL --mime-type -- "$p")
printf '\nMIME: %s\n' "$mime"
case $mime in
    image/*) timeout -k 1s 5s magick identify -verbose "$p" | head -n 140 ;;
    video/*|audio/*) timeout -k 1s 5s ffprobe -v error -show_format -show_streams "$p" ;;
    application/pdf) timeout -k 1s 5s pdfinfo "$p" ;;
esac
read -r -p 'Enter para voltar...' _ || :
