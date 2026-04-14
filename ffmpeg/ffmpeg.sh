#!/bin/bash

API="https://api.github.com/repos/BtbN/FFmpeg-Builds/releases"

json=$(curl -s -H "User-Agent: bash" "$API")

urls=$(echo "$json" | grep -oP 'https://[^"]*ffmpeg-n[^"]*win64-gpl[^"]*\.zip')

urls=$(echo "$urls" | grep -vi 'shared' | grep -vi 'dev')

second=$(echo "$urls" | sed -n '2p')

echo "$(basename "$second")"
echo "$second"

file=$(basename "$second")

curl -L -o "$file" "$second"

mkdir -p ffmpeg

unzip -j "$file" "*/bin/*" -d ffmpeg

rm "$file"

read -p "Press Enter to exit..."