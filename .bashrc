if ! pgrep -f "server.jar" >/dev/null && [ -t 0 ]; then
  /workspaces/minecraft-server/start.sh
fi
