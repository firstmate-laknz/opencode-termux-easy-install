#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# One-file bootstrap: makes OpenCode easy to install and use on Termux (Android ARM64).
# Can be run as:
#   bash opencode-termux-bootstrap.sh
# or hosted and run via:
#   curl -fsSL <raw-url> | bash

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"

info() { printf '\033[1;34m[info]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ok]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; }

need_cmd() { command -v "$1" >/dev/null 2>&1; }

main() {
  info "OpenCode for Termux — easy installer"

  # Platform checks
  if [[ ! -d "$PREFIX" ]] || [[ "${OSTYPE:-}" != linux-android* && ! -x "$PREFIX/bin/pkg" ]]; then
    err "This script is for Android Termux."
    err "For other systems use the official installer: curl -fsSL https://opencode.ai/install | bash"
    exit 1
  fi

  local arch
  arch="$(uname -m)"
  if [[ "$arch" != "aarch64" ]]; then
    err "Only ARM64/aarch64 Termux is supported (detected: $arch)."
    exit 1
  fi
  ok "Termux ARM64 detected"

  # Dependencies
  info "Ensuring dependencies (git curl tar coreutils ca-certificates resolv-conf)..."
  local missing_pkgs=() cmd
  need_cmd git      || missing_pkgs+=(git)
  need_cmd curl     || missing_pkgs+=(curl)
  need_cmd tar      || missing_pkgs+=(tar)
  need_cmd sha256sum || missing_pkgs+=(coreutils)
  [[ -f "$PREFIX/etc/tls/cert.pem" ]] || missing_pkgs+=(ca-certificates)
  [[ -f "$PREFIX/etc/resolv.conf"  ]] || missing_pkgs+=(resolv-conf)
  # dedupe
  if ((${#missing_pkgs[@]} > 0)); then
    local uniq=() p x seen
    for p in "${missing_pkgs[@]}"; do
      seen=0; for x in "${uniq[@]-}"; do [[ "$x" == "$p" ]] && seen=1; done
      ((seen==0)) && uniq+=("$p")
    done
    pkg install -y "${uniq[@]}"
  fi
  ok "Dependencies ready"

  # If already installed and healthy, keep it.
  if [[ -x "$PREFIX/bin/opencode" ]] && opencode --version >/dev/null 2>&1; then
    local cur
    cur="$(opencode --version 2>/dev/null | tail -n1)"
    ok "OpenCode already installed ($cur)"
    if [[ -x "$PREFIX/bin/opencode-termux" ]]; then
      info "Running health check..."
      if "$PREFIX/bin/opencode-termux" doctor; then
        echo
        ok "Already installed and healthy. You're good to go."
        print_next
        exit 0
      fi
      warn "Health check reported issues; attempting repair via updater..."
    else
      echo
      ok "OpenCode is installed. You're good to go."
      print_next
      exit 0
    fi
  fi

  # Install / repair using the verified community Termux package.
  # Prefer the existing managed updater (respects the installed checkout).
  local installed=0
  if [[ -x "$PREFIX/bin/opencode-termux-update" ]]; then
    info "Repairing via existing managed updater..."
    if "$PREFIX/bin/opencode-termux-update"; then installed=1; fi
  fi

  if (( installed == 0 )) && [[ -x "$PREFIX/bin/opencode-termux" ]]; then
    # Use manager install only when its checkout is usable; otherwise fall through to curl installers.
    info "Attempting managed install..."
    if "$PREFIX/bin/opencode-termux" install; then installed=1; 
    else warn "Managed install failed (possibly mismatched checkout); trying fresh installer..."; fi
  fi

  if (( installed == 0 )); then
    local url
    for url in \
      "https://raw.githubusercontent.com/C04-wq/opencode-termux/main/install.sh" \
      "https://raw.githubusercontent.com/Ahad364/opencode-termux/main/install.sh"; do
      info "Installing from: $url"
      if curl -fsSL "$url" | bash; then
        installed=1
        break
      else
        warn "Installer failed: $url"
      fi
    done
  fi

  if (( installed == 0 )); then
    err "Installation failed. Check internet/DNS and retry."
    err "Manual: curl -fsSL https://raw.githubusercontent.com/C04-wq/opencode-termux/main/install.sh | bash"
    exit 1
  fi

  export PATH="$PREFIX/bin:$PATH"
  hash -r 2>/dev/null || true

  # Verify
  info "Verifying..."
  local v
  v="$(opencode --version 2>/dev/null | tail -n1 || true)"
  if [[ "$v" != opencode\ v* ]]; then
    err "opencode did not start correctly after install."
    exit 1
  fi
  ok "Installed: $v"

  if [[ -x "$PREFIX/bin/opencode-termux" ]]; then
    "$PREFIX/bin/opencode-termux" doctor
  fi

  echo
  ok "OpenCode is ready to use on Termux!"
  print_next
}

print_next() {
  local v
  v="$(opencode --version 2>/dev/null | tail -n1 || echo '(not found)')"
  cat <<EOF

  Version:  $v

  Start:    opencode
  Status:   opencode-termux status
  Update:   opencode-termux update
  Doctor:   opencode-termux doctor
  Remove:   opencode-termux uninstall

First time:
  1. Run: opencode
  2. Configure your AI provider / API key inside OpenCode
  3. Start coding

Notes:
  - ARM64/aarch64 Termux only (no proot, no Node.js needed)
  - Updates are verified (SHA-256) and ask before installing
  - Your OpenCode settings/sessions are preserved on update/uninstall
EOF
}

main "$@"
