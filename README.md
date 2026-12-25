# Install & Use OpenCode on Termux (Android)

This is a practical, copy-paste guide for getting **OpenCode** running on Android via **Termux**.

## Requirements

- Android device with **Termux** installed
- **ARM64 / aarch64** device (most modern Android phones)
- Internet connection
- A provider/API key to use inside OpenCode (OpenCode itself is the client)

Check your device:

```bash
uname -m
# must print: aarch64
```

## Option A — One command (recommended)

This uses the verified Termux package (bundled musl runtime, no Node.js/npm needed on device):

```bash
curl -fsSL https://raw.githubusercontent.com/C04-wq/opencode-termux/main/install.sh | bash
```

Then run:

```bash
opencode
```

## Option B — Use the included bootstrap script

If you have this repo/folder locally:

```bash
bash ./opencode-termux-bootstrap.sh
```

The bootstrap script will:
- confirm you're on Termux ARM64
- install missing dependencies (`git curl tar coreutils ca-certificates resolv-conf`)
- install/repair OpenCode using a verified Termux runtime
- run `opencode-termux doctor` to confirm it works
- print the commands you need

## Option C — Manual (if you want to see each step)

```bash
pkg update
pkg install -y git curl tar coreutils ca-certificates resolv-conf
curl -fsSL https://raw.githubusercontent.com/C04-wq/opencode-termux/main/install.sh | bash
opencode --version
```

## Using OpenCode

Start it:

```bash
opencode
```

Show version / help:

```bash
opencode --version
opencode --help
```

Start in a specific project directory:

```bash
cd ~/your-project
opencode
```

On first run, configure an AI provider/API key inside OpenCode (follow the in-app prompts).

## Manage the installation

The Termux package installs a manager command:

```bash
opencode-termux status     # show install status/version/paths
opencode-termux doctor     # health check (runtime, launcher, certs, resolver)
opencode-termux update     # update to latest verified release
opencode-termux version    # manager + OpenCode version
opencode-termux uninstall  # remove runtime/launchers (keeps your data)
```

## How updates work

- When you launch `opencode` interactively, it may check for a newer verified release.
- If one exists, you'll be asked to **Install now** or **Wait** (it does not silently replace the runtime).
- You can always update manually with: `opencode-termux update`.

## Troubleshooting

**`opencode: command not found`**
```bash
hash -r
ls -l $PREFIX/bin/opencode
# if missing, rerun the installer:
curl -fsSL https://raw.githubusercontent.com/C04-wq/opencode-termux/main/install.sh | bash
```

**Not ARM64 / unsupported device**
```bash
uname -m
```
This Termux package supports `aarch64` only.

**TLS / DNS / download errors**
```bash
pkg install -y ca-certificates resolv-conf curl
curl -I https://github.com
```
Then rerun the installer.

**Installation is unhealthy**
```bash
opencode-termux doctor
opencode-termux install   # repair
```

**Check what was installed**
```bash
opencode-termux status
opencode --version
```

## Uninstall

```bash
opencode-termux uninstall
```

This removes the managed runtime and launchers but keeps your OpenCode settings/sessions/provider credentials.

## Notes / safety

- The installer verifies the downloaded runtime archive with a SHA-256 checksum before installing.
- It installs into Termux paths (`$PREFIX/bin`, `$PREFIX/lib/opencode-termux`) and does not require root.
- This is a community Termux packaging of upstream OpenCode; OpenCode itself is from https://github.com/anomalyco/opencode.
