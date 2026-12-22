#!/bin/sh
set -eu
cd "$(dirname "$0")/Pogonya"
mkdir -p ../Web
godot --headless --export-release Web
cd ../Web
gzip -6 -c index.wasm > index.wasm.gz.tmp
mv index.wasm.gz.tmp index.wasm.gz
sed -i 's/lang="en"/lang="ru"/;s|<img id="status-splash".*|<strong style="font: bold clamp(20px,5vw,60px) sans-serif">ДО ПТУ</strong><p style="font:18px sans-serif;color:#ffb531">Загружаем город…</p>|;s/#242424/#10192a/;s/bottom: 10%;/bottom: 23%; accent-color: #ffb531;/' index.html
# Load only the chosen song in the browser, keeping the initial download small.
mkdir -p music
cp -p ../Pogonya/track*.mp3 music/
