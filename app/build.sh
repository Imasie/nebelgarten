#!/bin/bash
# build.sh <repo> <gamever>
set -e; cd ~/app; REPO="$1"; VER="$2"
rm -rf pkg && cp -r ew pkg && mv pkg/electron.exe pkg/Nebelgarten.exe && rm -f pkg/resources/default_app.asar
mkdir -p pkg/resources/app && cp -r src/* pkg/resources/app/
cp ~/t/node_modules/three/build/three.min.js pkg/resources/app/game/
sed 's#<script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>#<script src="three.min.js"></script>#' /mnt/project-files/nebelgarten/index.html > pkg/resources/app/game/index.html
grep -q "const GAME_VERSION = $VER;" pkg/resources/app/game/index.html || { echo "GAME_VERSION passt nicht"; exit 1; }
printf '{"repo": "%s", "version": %s, "shell": 1}\n' "$REPO" "$VER" > pkg/resources/app/update.json
find pkg/locales -type f ! -name "de.pak" ! -name "en-US.pak" -delete; rm -f pkg/dxcompiler.dll
cp pkg/resources/app/game/index.html out-index.html
makensis -V2 -DOUTFILE="Nebelgarten-Setup.exe" -DGAMEVER=$VER installer.nsi
ls -la Nebelgarten-Setup.exe
