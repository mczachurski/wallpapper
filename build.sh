#!/bin/bash
set -e

cd "$(dirname "${BASH_SOURCE[0]}")"

swift build --configuration release
bin_path=$(swift build --configuration release --show-bin-path)

mkdir -p output
cp "$bin_path/wallpapper" "$bin_path/wallpapper-exif" output/
