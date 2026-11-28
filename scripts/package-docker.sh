#!/usr/bin/env bash
set -euo pipefail

tag=${1:-}
arch=${2:-}
out=${3:-}
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ || ! "$arch" =~ ^(amd64|arm64)$ || -z "$out" ]]; then
  echo 'Usage: bash scripts/package-docker.sh vX.Y.Z {amd64|arm64} OUTPUT_DIR' >&2
  exit 1
fi

api="ai-panel-studio-api:$tag"
web="ai-panel-studio-web:$tag"
for image in "$api" "$web"; do
  if [[ $(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$image") != "linux/$arch" ]]; then
    echo "Expected $image to be linux/$arch" >&2
    exit 1
  fi
done

mkdir -p "$out"
out=$(cd "$out" && pwd)
stage=$(mktemp -d "$out/bundle.XXXXXXXX")
trap 'rm -f -- "$stage/compose.yaml" "$stage/.env.example" "$stage/README.md" "$stage/images.tar.gz"; rmdir -- "$stage"' EXIT
sed "s/AI_PANEL_VERSION:-local/AI_PANEL_VERSION:-$tag/g" compose.yaml > "$stage/compose.yaml"
cp .env.example "$stage/"
cp docs/DOCKER.md "$stage/README.md"
docker image save "$api" "$web" | gzip -1 > "$stage/images.tar.gz"

archive="ai-panel-studio-$tag-linux-$arch.zip"
(
  cd "$stage"
  "${PYTHON:-python3}" -m zipfile -c "$out/$archive" compose.yaml .env.example README.md images.tar.gz
)
echo "$out/$archive"
