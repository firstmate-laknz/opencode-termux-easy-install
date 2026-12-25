# OpenCode on Termux (Android) — easy install

One command to install and verify **OpenCode** on **Android Termux (ARM64/aarch64)**.

## 1-command install

```bash
curl -fsSL https://raw.githubusercontent.com/firstmate-laknz/opencode-termux-easy-install/master/install.sh | bash
```

Then start OpenCode:

```bash
opencode
```

## What the installer does

- confirms you are on Termux ARM64 (`aarch64`)
- installs missing dependencies (`git`, `curl`, `tar`, `coreutils`/`sha256sum`, CA certs, resolver)
- installs/repairs a verified OpenCode Termux runtime (no Node.js/npm required on device)
- runs a health check (`opencode-termux doctor`)
- prints the exact commands to use

It is safe to rerun: if OpenCode is already installed and healthy, it will detect that and exit without breaking anything.

## Requirements

- Android + [Termux](https://termux.dev/)
- ARM64 / `aarch64` device
- Internet connection
- An AI provider/API key configured inside OpenCode on first use

Check architecture:

```bash
uname -m
# expected: aarch64
```

## Use OpenCode

```bash
opencode                 # start OpenCode
opencode --version       # confirm version
opencode --help          # CLI help
```

Start in a project:

```bash
cd ~/your-project
opencode
```

On first run, configure your provider/API key inside OpenCode.

## Manage / update / troubleshoot

```bash
opencode-termux status     # show install status/version/paths
opencode-termux doctor     # health check
opencode-termux update     # update to latest verified release
opencode-termux uninstall  # remove runtime/launchers (keeps your data)
```

If `opencode` is not found after install:

```bash
hash -r
opencode --version
```

If you get TLS/DNS errors:

```bash
pkg install -y ca-certificates resolv-conf curl
```

## How it works

This bootstrap uses the verified community Termux packaging for OpenCode (bundled musl runtime built for Android Termux). It prefers the existing managed updater when present, and falls back to known verified installers.

- Upstream OpenCode: https://github.com/anomalyco/opencode
- Termux packaging reference: https://github.com/C04-wq/opencode-termux

## License

MIT (this bootstrap). OpenCode and the Termux packaging have their own upstream licenses.
