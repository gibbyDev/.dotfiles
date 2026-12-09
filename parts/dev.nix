# Formatter and development shells (`nix develop .#golang`, ...).
{ config, inputs, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      # add-secret <file|-> <path under secrets/>: encrypt a file into the repo
      add-secret = pkgs.writeShellApplication {
        name = "add-secret";
        runtimeInputs = with pkgs; [
          sops
          git
          coreutils
        ];
        text = ''
          [ $# -eq 2 ] || { echo "usage: add-secret <file|-> <path under secrets/>" >&2; exit 1; }
          src=$1
          [ "$src" = - ] && src=/dev/stdin || src=$(realpath "$src")
          cd "$(git rev-parse --show-toplevel)"
          dest=secrets/$2
          mkdir -p "$(dirname "$dest")"
          sops encrypt --filename-override "$dest" --input-type binary --output-type binary "$src" > "$dest.tmp"
          mv "$dest.tmp" "$dest"
          git add "$dest"
          echo "encrypted -> $dest"
        '';
      };
    in
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = builtins.attrValues config.flake.overlays;
        config.allowUnfree = true;
      };

      formatter = pkgs.nixfmt;

      devShells = {
        # Working on this repo: formatting, linting and secrets tooling
        default = pkgs.mkShell {
          name = "dotfiles-shell";
          packages = with pkgs; [
            nixfmt
            statix
            deadnix
            sops
            age
            mkpasswd
            add-secret
          ];
          shellHook = "git config core.hooksPath .githooks";
        };

        golang = pkgs.mkShell {
          name = "golang-shell";
          packages = with pkgs; [
            go
            templ
            git
            curl
            gnumake
          ];
          shellHook = ''
            export GOPATH=$HOME/go
            export GO111MODULE=on
            export PATH=$GOPATH/bin:$PATH

            echo "Golang dev shell ready: $(go version)"
            echo "HTMX is front-end only: include <script src='https://unpkg.com/htmx.org@1.11.1'></script> in HTML"
          '';
        };

        jetzig = pkgs.mkShell {
          name = "jetzig-shell";
          packages = with pkgs; [
            zig
            git
            gnumake
            pkg-config
            openssl
          ];
          shellHook = ''
            export JETZIG_HOME=$HOME/.jetzig
            export ZIG_GLOBAL_CACHE_DIR=$HOME/.cache/zig
            export PATH=$JETZIG_HOME/zig-out/bin:$PATH

            if [ ! -d "$JETZIG_HOME" ]; then
              echo "Cloning Jetzig into $JETZIG_HOME ..."
              git clone https://github.com/jetzig-framework/jetzig "$JETZIG_HOME"
            fi

            if [ ! -f "$JETZIG_HOME/zig-out/bin/jetzig" ]; then
              echo "Building Jetzig..."
              (cd "$JETZIG_HOME" && zig build -Doptimize=ReleaseSafe)
            fi

            echo "Jetzig dev shell ready: $(command -v jetzig || echo 'jetzig not found')"
          '';
        };

        mern = pkgs.mkShell {
          name = "mern-shell";
          packages = with pkgs; [
            nodejs
            yarn
            mongodb-tools
            git
            curl
            openssl
            gnumake
          ];
          shellHook = ''
            export PATH=$PWD/node_modules/.bin:$PATH
            export MONGO_URL="mongodb://localhost:27017"

            echo "MERN dev shell ready: node $(node -v), npm $(npm -v)"
          '';
        };

        flutter = pkgs.mkShell {
          name = "flutter-shell";
          packages = with pkgs; [
            flutter
            dart
            android-tools
            jdk21
            kotlin
            gradle
          ];
          shellHook = ''
            export ANDROID_HOME="''${ANDROID_HOME:-$HOME/Android/Sdk}"
            export ANDROID_SDK_ROOT="$ANDROID_HOME"

            echo "Flutter dev shell ready"
            echo "Next steps: flutter doctor | flutter create my_app | cd my_app && flutter run"
          '';
        };
      };
    };
}
