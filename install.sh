#!/usr/bin/env bash
# Bootstrap a new machine: create hosts/<hostname> from the template and switch to it.
set -euo pipefail

DOTFILES="$HOME/.dotfiles"
AGE_KEY=/var/lib/sops-nix/key.txt

die() { echo "❌ $*" >&2; exit 1; }

[ -d "$DOTFILES" ] || die ".dotfiles not found at $DOTFILES"
cd "$DOTFILES"
git config core.hooksPath .githooks # blocks committing unencrypted secrets

read -rp "🖥  Hostname for this machine [$(hostname)]: " host
host=${host:-$(hostname)}
[[ $host =~ ^[a-zA-Z0-9-]+$ ]] || die "Invalid hostname '$host'."
HOST_DIR="hosts/$host"
[ ! -e "$HOST_DIR" ] || die "Host '$host' already exists, pick another name."

read -rp "👤 Username [$USER]: " username
username=${username:-$USER}

# Main Hyprland modifier. Use ALT in a VM whose host or console grabs the Super key.
read -rp "⌨️  Hyprland modifier key, SUPER or ALT [SUPER]: " mod_key
mod_key=${mod_key:-SUPER}
mod_key=${mod_key^^}
[[ $mod_key =~ ^(SUPER|ALT)$ ]] || die "Invalid modifier '$mod_key', use SUPER or ALT."

# With secrets/password-hash present the account password comes from it. Without the age
# key the user would have no password, so stop before building.
if [ -f secrets/password-hash ] && ! sudo test -f "$AGE_KEY"; then
  echo "❌ secrets/password-hash exists but $AGE_KEY is missing."
  echo "   Copy your age key there first: sudo install -D -m 600 keys.txt $AGE_KEY"
  exit 1
fi

# stateVersion records the release this machine was installed with (e.g. 26.05)
state_version=$(nixos-version | cut -d. -f1,2)

echo "📁 Creating $HOST_DIR from template..."
cp -r hosts/template "$HOST_DIR"
sed -i -e "s/REPLACE_USER/$username/g" -e "s/REPLACE_STATE_VERSION/$state_version/g" \
  -e "s/REPLACE_MOD_KEY/$mod_key/g" \
  "$HOST_DIR/configuration.nix" "$HOST_DIR/home.nix"
sudo nixos-generate-config --show-hardware-config > "$HOST_DIR/hardware-configuration.nix"

# Flakes only see files tracked by git
git add "$HOST_DIR"

echo "🚀 Building $host..."
sudo nixos-rebuild switch --flake ".#$host"

echo "✅ Installation complete! Commit $HOST_DIR to keep this machine's config."
