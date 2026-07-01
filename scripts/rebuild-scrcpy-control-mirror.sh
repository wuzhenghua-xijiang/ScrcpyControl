#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "usage: $0 /path/to/scrcpy-v4.0-src /path/to/scrcpy-macos-aarch64-v4.0" >&2
  exit 2
fi

scrcpy_src=$1
dist_dir=$2
repo_root=$(cd "$(dirname "$0")/.." && pwd)
patch_file="$repo_root/patches/scrcpy-v4.0-cjk-text-paste.patch"
build_dir="$scrcpy_src/x-scrcpy-control"
bundle_tmp="$scrcpy_src/x-scrcpy-control-bundle"

if [[ ! -f "$dist_dir/scrcpy-server" ]]; then
  echo "missing scrcpy-server in $dist_dir" >&2
  exit 1
fi

cd "$scrcpy_src"
if ! git apply --check "$patch_file" >/dev/null 2>&1; then
  echo "patch is already applied or cannot be applied cleanly" >&2
else
  git apply "$patch_file"
fi

rm -rf "$build_dir" "$bundle_tmp"
PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin \
PKG_CONFIG_PATH=/opt/homebrew/lib/pkgconfig:/opt/homebrew/share/pkgconfig \
meson setup "$build_dir" --buildtype=release --strip -Db_lto=true \
  -Dcompile_server=false \
  -Dportable=true \
  -Dprebuilt_server="$dist_dir/scrcpy-server" \
  -Dusb=false

PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin \
PKG_CONFIG_PATH=/opt/homebrew/lib/pkgconfig:/opt/homebrew/share/pkgconfig \
ninja -C "$build_dir"

mkdir -p "$bundle_tmp"
cp "$build_dir/app/scrcpy" "$bundle_tmp/ScrcpyControlMirror"
cp "$dist_dir/scrcpy-server" "$bundle_tmp/scrcpy-server"

python3 - "$bundle_tmp" <<'PY'
import os
import shutil
import subprocess
import sys

bundle = sys.argv[1]
bin_path = os.path.join(bundle, "ScrcpyControlMirror")
seen = set()
queue = [bin_path]
copy_map = {}

def deps(path):
    out = subprocess.check_output(["otool", "-L", path], text=True)
    result = []
    for line in out.splitlines()[1:]:
        line = line.strip()
        if not line:
            continue
        dep = line.split(" (", 1)[0]
        if dep.startswith("/opt/homebrew/"):
            result.append(dep)
    return result

while queue:
    path = queue.pop(0)
    for dep in deps(path):
        if dep in seen:
            continue
        seen.add(dep)
        real = os.path.realpath(dep)
        name = os.path.basename(dep)
        if name.endswith(".dylib") and os.path.islink(dep):
            name = os.path.basename(real)
        dest = os.path.join(bundle, name)
        if not os.path.exists(dest):
            shutil.copy2(real, dest)
            os.chmod(dest, 0o755)
        copy_map[dep] = dest
        queue.append(dest)

for dep, dest in list(copy_map.items()):
    alias = os.path.basename(dep)
    alias_dest = os.path.join(bundle, alias)
    if alias != os.path.basename(dest) and not os.path.exists(alias_dest):
        shutil.copy2(dest, alias_dest)
        os.chmod(alias_dest, 0o755)

files = [bin_path] + [
    os.path.join(bundle, f)
    for f in os.listdir(bundle)
    if f.endswith(".dylib")
]
for file_path in files:
    base = os.path.basename(file_path)
    if file_path.endswith(".dylib"):
        subprocess.check_call(["install_name_tool", "-id", "@loader_path/" + base, file_path])
    for dep in deps(file_path):
        dep_name = os.path.basename(dep)
        target = "@loader_path/" + dep_name
        if not os.path.exists(os.path.join(bundle, dep_name)):
            target = "@loader_path/" + os.path.basename(os.path.realpath(dep))
        subprocess.check_call(["install_name_tool", "-change", dep, target, file_path])
PY

cp "$bundle_tmp/ScrcpyControlMirror" "$dist_dir/ScrcpyControlMirror"
cp "$bundle_tmp"/*.dylib "$dist_dir/"
for f in "$dist_dir"/*.dylib "$dist_dir/ScrcpyControlMirror"; do
  codesign --force --sign - "$f"
done

echo "built patched ScrcpyControlMirror into $dist_dir"
