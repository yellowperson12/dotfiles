#!/usr/bin/env bash
if [[ $# -ne 2 || ! -f $1 || ! -f $2 ]]; then
    echo 'Selecione exatamente dois arquivos regulares (Space).'
    read -r -p 'Enter para voltar...' _ || :
    exit 1
fi
exec nvim -d -- "$@"
