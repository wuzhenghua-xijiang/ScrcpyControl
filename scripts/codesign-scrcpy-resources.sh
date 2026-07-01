#!/usr/bin/env sh
set -eu

resource_dir=${1:?resource directory is required}

if [ ! -d "$resource_dir" ]; then
  echo "missing scrcpy resource directory: $resource_dir" >&2
  exit 1
fi

find "$resource_dir" -maxdepth 1 -name '*.dylib' -exec /usr/bin/codesign --force --sign - {} +

mirror="$resource_dir/ScrcpyControlMirror"
if [ -f "$mirror" ]; then
  /usr/bin/codesign --force --sign - "$mirror"
fi
