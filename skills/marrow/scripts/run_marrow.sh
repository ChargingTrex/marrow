#!/bin/sh
# Portable runner for marrow (native on Linux or via blood-toolchain Docker on Intel macOS).
# Honors MARROW_BIN and MARROW_DOCKER_ARGS (e.g. "-p 3000:3000" for `marrow serve`).
set -eu

script_dir=$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd -P)

# Locate workspace root containing marrow/out/marrow.
search=$script_dir
root=""
while [ "$search" != "/" ]; do
  if [ -x "$search/marrow/out/marrow" ]; then
    root=$search
    break
  fi
  if [ -x "$search/out/marrow" ] && [ -f "$search/workspace.blood" ]; then
    root=$(dirname -- "$search")
    break
  fi
  search=$(dirname -- "$search")
done

if [ -n "${MARROW_BIN:-}" ] && [ -x "$MARROW_BIN" ]; then
  exec "$MARROW_BIN" "$@"
fi

if [ -z "$root" ]; then
  echo "run_marrow.sh: marrow/out/marrow not found. Build it with:" >&2
  echo "  cd marrow/apps/marrow && ../../bin/blood build -o ../../out/marrow" >&2
  exit 2
fi

bin="$root/marrow/out/marrow"
if [ "$(uname -s)" = "Linux" ]; then
  exec "$bin" "$@"
fi

cwd=$(pwd -P)
case "$cwd/" in
  "$root"/*) mount=$root ;;
  *) mount=$cwd ;;
esac

export PATH="/usr/local/bin:/Applications/Docker.app/Contents/Resources/bin:/opt/homebrew/bin:$PATH"
if ! command -v docker >/dev/null 2>&1; then
  echo "run_marrow.sh: docker not found (required on Intel macOS to run Linux marrow binary)" >&2
  exit 2
fi

# shellcheck disable=SC2086  # MARROW_DOCKER_ARGS is meant to split into words.
if [ "$mount" = "$root" ]; then
  exec docker run --rm --init -i ${MARROW_DOCKER_ARGS:-} \
    --mount "type=bind,source=$root,target=$root" \
    -w "$cwd" \
    blood-toolchain "$bin" "$@"
else
  exec docker run --rm --init -i ${MARROW_DOCKER_ARGS:-} \
    --mount "type=bind,source=$root,target=$root" \
    --mount "type=bind,source=$cwd,target=$cwd" \
    -w "$cwd" \
    blood-toolchain "$bin" "$@"
fi
