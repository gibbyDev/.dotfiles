# Secrets

Everything here except this file and `id_ed25519.pub` is encrypted with
[sops](https://github.com/getsops/sops) + [age](https://github.com/FiloSottile/age), so it is safe
to commit even to a public repo. Each file switches its feature on as soon as it exists
(`system/secrets.nix`), and the build refuses to run if one isn't encrypted.

| File                        | Becomes                                                   |
| --------------------------- | --------------------------------------------------------- |
| `password-hash`             | your login password (accounts become immutable)           |
| `git-credentials`           | read-only git credential store (all HTTPS git hosts)      |
| `home/<path>`               | `~/<path>`, e.g. `home/.ssh/id_ed25519`, `home/.config/gh/hosts.yml` |
| `home/.ssh/keys/<name>`     | `~/.ssh/keys/<name>`, an SSH key for specific servers      |
| `home/.ssh/config.d/servers`| private `Host` blocks for `sshm` (edit with `sshm edit`)  |
| `misc/<name>`              | `/run/secrets/misc/<name>`, readable by you (e.g. a Protonmail password) |
| `vpn/<name>.ovpn`           | `sudo systemctl start openvpn-<name>`                     |
| `vpn/<name>.auth`           | optional username/password lines for that VPN             |
| `id_ed25519.pub` (plain)    | `~/.ssh/id_ed25519.pub` and your `authorized_keys`        |

The only thing you carry between machines is the age key. Keep a copy somewhere safe (a password manager):
if you lose it, these files cannot be decrypted.

## One-time setup (this machine)

```sh
nix develop                      # sops, age, mkpasswd, add-secret

# 1. Create the age key and put its public key (age1...) in .sops.yaml
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
$EDITOR .sops.yaml
sudo install -D -m 600 ~/.config/sops/age/keys.txt /var/lib/sops-nix/key.txt

# 2. Encrypt your password, SSH key and logins into the repo
mkpasswd -m yescrypt | add-secret - password-hash
add-secret ~/.ssh/id_ed25519 home/.ssh/id_ed25519
cp ~/.ssh/id_ed25519.pub secrets/id_ed25519.pub && git add secrets/id_ed25519.pub
add-secret ~/.git-credentials git-credentials
add-secret ~/.config/gh/hosts.yml home/.config/gh/hosts.yml
sudo cat ~/homelab.ovpn | add-secret - vpn/homelab.ovpn

# 3. Switch. Home Manager moves the old plaintext files aside as *.hm-backup
sudo nixos-rebuild switch --flake .

# 4. Once git, gh and ssh work, delete the plaintext copies
rm ~/.ssh/id_ed25519.hm-backup ~/.config/gh/hosts.yml.hm-backup ~/.git-credentials
```

To log in to another app or git host later, add its token/config file the same way
(`add-secret <file> home/<path>`) and rebuild. Re-running `add-secret` overwrites a file.
`SOPS_AGE_KEY_FILE` isn't needed: sops finds `~/.config/sops/age/keys.txt` by itself.

## New machine

1. Install NixOS and clone this repo to `~/.dotfiles`.
2. Put the age key at `/var/lib/sops-nix/key.txt`:
   `sudo install -D -m 600 keys.txt /var/lib/sops-nix/key.txt`
3. Run `./install.sh`. After the first switch your password, SSH key, git/gh logins and VPN
   are in place, and your servers already trust the machine. Unlock LastPass once in Firefox.
