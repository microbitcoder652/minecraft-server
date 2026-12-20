# Minecraft Server on GitHub Codespaces

A Java Edition Minecraft server that runs inside a GitHub Codespace and is made public with a [playit.gg](https://playit.gg) tunnel. A start script asks which version to run (`1.20.1` or `26.4.1`), starts the tunnel daemon, then launches the server.

> GitHub Pages (`github.io`) cannot host a Minecraft server. This project uses Codespaces instead.

## Repository layout

```
minecraft_servers/
  start.sh          # asks for a version, starts playit, launches the server
  1.20.1/
    server.jar      # not committed, download it (see below)
  26.4.1/
    server.jar      # not committed, download it (see below)
.gitignore
README.md
```

Each version has its own folder so its world, `server.properties` and `eula.txt` stay separate. Never share one folder between versions: a newer version upgrades the world, and an older server can no longer load it.

## First-time setup

### 1. Java

Check what you have:

```bash
java -version
```

- 1.20.1 needs Java 17 or newer (Java 21 works).
- Check Mojang's release notes for the Java version that 26.4.1 requires. It may be newer than 21.

### 2. Download the server jars

Put each jar in its version folder and name it `server.jar`.

```bash
cd minecraft_servers
mkdir -p 1.20.1 26.4.1
curl -o 1.20.1/server.jar https://piston-data.mojang.com/v1/objects/84194a2f286ef7c14ed7ce0090dba59902951553/server.jar
```

For 26.4.1, get the server jar link from the official Minecraft download page or the version manifest, then use the same `curl -o 26.4.1/server.jar <url>` pattern.

A vanilla jar is roughly 50 MB. If the file is 0 bytes, the download failed.

### 3. Accept the EULA

Run each server once so it creates `eula.txt`, then set `eula=true` in that file.

### 4. Install and claim playit

```bash
playit
```

1. Open the claim link it prints and approve the agent on your playit.gg account.
2. On the playit dashboard, create a **Minecraft Java** tunnel pointing to `127.0.0.1:25565`.
3. Share the address playit gives you. Do not use the `app.github.dev` forwarded-port address, because it only carries web traffic.

You only need to claim the agent once.

## Starting the server

```bash
cd minecraft_servers
chmod +x start.sh
./start.sh
```

Type `1.20.1` or `26.4.1` when asked.

### `start.sh`

```bash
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
```

### Ask automatically when a terminal opens (optional)

Add this to the end of `~/.bashrc`, and adjust the path if your folder is elsewhere:

```bash
if ! pgrep -f "server.jar" >/dev/null && [ -t 0 ]; then
  /workspaces/minecraft-server/minecraft_servers/start.sh
fi
```

## Stopping

Type `stop` in the server console. This saves the world and shuts down cleanly. Avoid `kill -9`, which skips the save.

Stop the Codespace from the GitHub dashboard when you finish, so you do not use up your monthly quota.

## Memory

The script uses `-Xmx9G -Xms6G`, which suits the 16 GB Codespace machine. On a smaller machine, lower both values. Run `free -h` to see how much memory you have.

## Notes and limits

- **Quota:** free GitHub accounts get a limited number of Codespaces core-hours per month.
- **Not 24/7:** an idle Codespace stops, and the server and tunnel stop with it. Run `./start.sh` again after restarting.
- **One version at a time:** both versions use port 25565, and the tunnel points at that port.
- **Terms:** check GitHub's terms of service before relying on Codespaces as a public game host.
- **Offline mode:** if `online-mode` is `false` in `server.properties`, anyone can join under any username. Use a whitelist or set it to `true`.
- **Warnings:** the `sun.misc.Unsafe` lines in the log come from a bundled library and are harmless.

## Troubleshooting

| Problem | Likely cause and fix |
| --- | --- |
| `error get sock opt` on the github.dev address | Codespaces forwarded ports only carry HTTP. Join through the playit address. |
| `systemctl` says systemd is not running | Codespaces has no systemd. Run `playitd` yourself, as `start.sh` does. |
| `playitd error: Failed to bind to socket` | The `/run/playit` folder is missing or not owned by you. Create it and `chown` it. |
| `No key dimensions in MapLike` | The world's `level.dat` is corrupted. Rename the world folder to let the server make a new one, or restore `level.dat_old`. |
| Class file version error | The Java version is too old for that Minecraft version. Install a newer Java. |
| Git push rejected for a large file | GitHub rejects files over 100 MB. Keep worlds and jars out of git. |

## Git hygiene

`.gitignore` should contain:

```
world*/
logs/
*.jar
libraries/
versions/
cache/
crash-reports/
```

Worlds grow past GitHub's 100 MB file limit quickly, so back them up somewhere other than git.
