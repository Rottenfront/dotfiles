#!/usr/bin/env bash
set -euo pipefail
# Test the CAD 17 minimum GL version while keeping the legacy renderer usable.
export MESA_GL_VERSION_OVERRIDE=3.3
export MESA_GLSL_VERSION_OVERRIDE=330
export WINEDEBUG="${WINEDEBUG:--all,err+all,warn+opengl}"
exec "$HOME/.local/bin/tflex17" cad "$@"
