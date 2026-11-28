#!/usr/bin/env bash
# Hook PreToolUse: impide editar migraciones ya aplicadas.
# Claude Code envía por stdin un JSON con la herramienta y sus parámetros.
# Salir con código 2 bloquea la acción y devuelve el mensaje de stderr al modelo.

ruta=$(jq -r '.tool_input.file_path // empty')

if [[ "$ruta" == *"/Migrations/"* ]]; then
  echo "Bloqueado: las migraciones aplicadas no se modifican (ver AGENTS.md). Crear una migración nueva." >&2
  exit 2
fi

exit 0
