#!/bin/bash
cd "$(dirname "$(readlink -f "$0")")" || exit 1

while true; do
  read -rp "Which version, 1.20.1 or 26.4.1? " VERSION
  case "$VERSION" in
    1.20.1|26.4.1) break ;;
    *) echo "Type exactly 1.20.1 or 26.4.1." ;;
  esac
done

if [ ! -f "$VERSION/server.jar" ]; then
  echo "Missing $VERSION/server.jar"
  exit 1
fi

# start the playit daemon if it isn't already running
if ! pgrep -x playitd >/dev/null; then
  sudo mkdir -p /run/playit
  sudo chown "$USER" /run/playit
  playitd > ~/playitd.log 2>&1 &
  sleep 3
fi

cd "$VERSION" || exit 1
java -Xmx9G -Xms6G --enable-native-access=ALL-UNNAMED -jar server.jar nogui