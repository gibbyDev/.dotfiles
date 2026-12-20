{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # CLI
    tree
    unzip
    ripgrep
    fzf
    lsd
    bat
    nix-search-tv
    lazygit
    fastfetch
    ffmpeg
    imagemagick
    w3m
    cava

    # Development
    nodejs_22
    zig
    tailwindcss
    templ
    air
    tilt
    protobuf
    go-blueprint
    (writeShellScriptBin "protoc-gen-go" ''
      export PATH=$HOME/.go/bin:$PATH
      go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
    '')
    (writeShellScriptBin "protoc-gen-go-grpc" ''
      export PATH=$HOME/.go/bin:$PATH
      go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
    '')

    # Desktop
    gimp
    screenkey
    nwg-displays
  ];
}
