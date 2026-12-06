#!/bin/bash
# Run a command inside the k2d-rt container.
#   K2D_REPO   your Keshin2D-Unlimited checkout      (mounted at /repo, working dir)
#   K2D_WORK   work folder for generated images       (mounted at /work, KESHIN2D_WORK=/work/k2d)
#   GROK_HOME  folder holding your Grok CLI login     (mounted at /root; run `grok login` once inside)
#   K2D_SHIM   folder containing shim/codex           (default: ../shim next to this script)
# Example: ./k2d.sh './.venv/bin/python -I partsgen/tools/pipeline.py check'
HERE=$(cd "$(dirname "$0")" && pwd)
: "${K2D_REPO:?set K2D_REPO}" "${K2D_WORK:?set K2D_WORK}" "${GROK_HOME:?set GROK_HOME}"
K2D_SHIM=${K2D_SHIM:-$HERE/../shim}
EXTRA=()
[ -n "$ESRGAN_SSH_KEY" ] && EXTRA+=(-v "$ESRGAN_SSH_KEY:/sshk/key:ro" -v "${ESRGAN_KNOWN_HOSTS:-$HOME/.ssh/known_hosts}:/sshk/known_hosts:ro" -e ESRGAN_REMOTE)
[ -e /dev/dri ] && EXTRA+=(--device /dev/dri)
exec docker run --rm -i "${EXTRA[@]}" -v "$K2D_REPO:/repo" -v "$K2D_WORK:/work" -v "$GROK_HOME:/root" -v "$K2D_SHIM:/shim:ro" \
  -e KESHIN2D_WORK=/work/k2d -e CODEX_EXE=/shim/codex -w /repo k2d-rt bash -c "$*"
