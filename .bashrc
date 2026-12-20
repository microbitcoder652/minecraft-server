if ! pgrep -f "server.jar" >/dev/null && [ -t 0 ]; then
  /workspaces/minecraft-server/minecraft_servers/start.sh
fi