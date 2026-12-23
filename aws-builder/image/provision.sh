#!/usr/bin/env bash
# Installs the build machine's software, once, while Packer makes the image (builder.pkr.hcl).
# Runs as root on that machine. Never run it on your own computer.
set -euo pipefail
[ -d /tmp/routing ] || { echo "provision: only for Packer's machine" >&2; exit 2; }
export DEBIAN_FRONTEND=noninteractive
cloud-init status --wait >/dev/null || true

apt-get update -q
apt-get upgrade -yq
# The compilers (clang also compiles C for the wasm checks), what Actions' own steps call, and the
# software graphics driver of the window's tests, as scripts/github-machine.sh installs it.
apt-get install -yq --no-install-recommends \
  build-essential clang lld cmake pkg-config \
  git curl ca-certificates jq python3 tar xz-utils zstd unzip procps time file fontconfig \
  iptables mesa-vulkan-drivers libvulkan1
# Nothing may hold a build up, or start one of these minutes after a boot.
systemctl disable --now apt-daily.timer apt-daily-upgrade.timer unattended-upgrades.service || true
# Nobody signs in to this machine: it has no key and its network lets nothing in.
systemctl disable ssh.socket ssh.service || true

# The account builds run as. No sudo: a build can't undo the shutdown timers.
useradd --create-home --shell /bin/bash runner

# The steps below run as `runner`, so its files are its own.
sudo -u runner -H env RUST_TOOLCHAINS="$RUST_TOOLCHAINS" bash -euo pipefail <<'RUST'
cd ~
curl --proto '=https' --tlsv1.2 -fsSL https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init -o rustup-init
curl --proto '=https' --tlsv1.2 -fsSL https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init.sha256 |
  awk '{print $1 "  rustup-init"}' | sha256sum -c -
chmod +x rustup-init
./rustup-init -y --no-modify-path --default-toolchain none
rm rustup-init
first=
for t in $RUST_TOOLCHAINS; do
  ~/.cargo/bin/rustup toolchain install "$t" --profile minimal \
    --component rustfmt --component clippy --target wasm32-unknown-unknown
  # Some of the workflow's actions ask for Rust outside the checkout that pins it.
  if [ -z "$first" ]; then first=$t; ~/.cargo/bin/rustup default "$t"; fi
done
RUST

# GitHub's runner. It updates itself at launch if GitHub asks for a newer one.
install -d -o runner -g runner /home/runner/actions-runner
cd /home/runner/actions-runner
curl -fsSL "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz" -o /tmp/runner.tar.gz
echo "$RUNNER_SHA256  /tmp/runner.tar.gz" | sha256sum -c -
sudo -u runner tar -xzf /tmp/runner.tar.gz
./bin/installdependencies.sh

install -d /opt/routing
install -m 0755 /tmp/routing/boot.sh /tmp/routing/job-started.sh /opt/routing/
install -m 0644 /tmp/routing/routing-*.service /tmp/routing/routing-*.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable routing-builder.service routing-deadline.timer
# scripts/github-machine.sh sees this and leaves the installing out.
printf 'made %s\n' "$(date -u +%FT%TZ)" >/etc/routing-builder

# Nothing of this session stays in the image: no keys, no machine identity, no logs.
rm -rf /tmp/routing /tmp/runner.tar.gz /var/lib/apt/lists/*
rm -f /root/.ssh/authorized_keys /home/ubuntu/.ssh/authorized_keys /etc/ssh/ssh_host_*
cloud-init clean --logs --machine-id
fstrim -av || true
