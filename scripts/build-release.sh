#!/usr/bin/env bash
# Packages Kuvia into output/kuvia-VERSION.zip with a SHA-256 checksum file.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 VERSION (e.g. 1.2.3 or v1.2.3)" >&2
  exit 1
fi

version="${1#v}"
if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
  echo "invalid version '$1': expected semver like 1.2.3 or v1.2.3" >&2
  exit 1
fi

for cmd in zip sha256sum npm; do
  if ! command -v "$cmd" >/dev/null; then
    echo "required command '$cmd' not found: install it and retry" >&2
    exit 1
  fi
done

root="$(cd "$(dirname "$0")/.." && pwd)"
output="$root/output"
name="kuvia-$version"
stage="$output/$name"

rm -rf "$output"
mkdir -p "$stage"

cp -r "$root/bin" "$root/resources" "$root/web" "$stage/"
cp "$root/package.json" "$root/package-lock.json" "$root/README.md" \
  "$root/LICENSE" "$stage/"
find "$stage" -name '*.test.js' -delete
rm -f "$stage/web/jsconfig.json"
(cd "$stage" && npm pkg set "version=$version")

(cd "$output" && zip -qr "$name.zip" "$name" && rm -rf "$name")
(cd "$output" && sha256sum "$name.zip" >"$name.sha256.txt")

echo "built $output/$name.zip"
