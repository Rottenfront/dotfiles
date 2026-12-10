#!/usr/bin/env bash
set -euo pipefail
# Values used by Top Systems' start-t-flex-cad-17.sh for Wine/Mesa.
export MESA_GL_VERSION_OVERRIDE=3.2
export MESA_GLSL_VERSION_OVERRIDE=330
export WINEDEBUG="${WINEDEBUG:--all,err+all,warn+opengl}"
exec "$HOME/.local/bin/tflex17" cad "$@"
