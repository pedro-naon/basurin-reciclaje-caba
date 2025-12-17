#!/usr/bin/env sh
# Basurín - inicia el servidor web en http://localhost:3050 (macOS / Linux)
cd "$(dirname "$0")" || exit 1
command -v swipl >/dev/null 2>&1 || { echo "No se encontró SWI-Prolog: https://www.swi-prolog.org/download/stable"; exit 1; }
exec swipl -g iniciar_web prolog/main.pl
