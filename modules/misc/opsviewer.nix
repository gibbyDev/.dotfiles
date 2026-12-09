# OpsViewer client for NixOS, repackaged from the Debian build (untested on NixOS).
# Use:  nix-build -E 'with import <nixpkgs> {}; callPackage ./opsviewer.nix {}'
#   or: environment.systemPackages = [ (pkgs.callPackage ./opsviewer.nix { }) ];
{ lib, stdenv, dpkg, autoPatchelfHook, wrapGAppsHook3, makeWrapper
, gtk3, glib, cairo, pango, harfbuzz, atk, gdk-pixbuf, fontconfig, libepoxy, dbus
, libxkbcommon, wayland, xorg, libxdo, alsa-lib, libpulseaudio, libva, libvdpau
, gst_all_1, fuse3, systemd, curl, zlib, pipewire, xdotool, xclip }:

stdenv.mkDerivation {
  pname = "opsviewer";
  version = "1.5.4+opsviewer.1";

  src = ./opsviewer_1.5.4+opsviewer.1_amd64.deb;

  nativeBuildInputs = [ dpkg autoPatchelfHook wrapGAppsHook3 makeWrapper ];
  buildInputs = [
    gtk3 glib cairo pango harfbuzz atk gdk-pixbuf fontconfig libepoxy dbus
    libxkbcommon wayland zlib stdenv.cc.cc.lib
    xorg.libX11 xorg.libXfixes xorg.libXtst xorg.libxcb
    gst_all_1.gstreamer gst_all_1.gst-plugins-base
    libpulseaudio
  ];
  # Opened at run time with dlopen, so they must be on the library path too.
  runtimeDependencies = [ libxdo alsa-lib libpulseaudio libva libvdpau fuse3 systemd pipewire
                          gtk3 xorg.libX11 xorg.libXtst xorg.libXfixes ];

  unpackPhase = "dpkg-deb -x $src .";
  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;   # wrapped manually below so PATH can be set too

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share $out/bin
    cp -r usr/share/rustdesk $out/share/opsviewer
    cp -r usr/share/applications usr/share/icons $out/share/ 2>/dev/null || true
    # Desktop entries point at the Debian path; repoint them.
    sed -i "s|^Exec=.*rustdesk|Exec=$out/bin/opsviewer|" $out/share/applications/*.desktop || true
    # The systemd unit and polkit files are not used here (see the NixOS service below).
    rm -rf $out/share/opsviewer/files
    makeWrapper $out/share/opsviewer/rustdesk $out/bin/opsviewer \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : ${lib.makeBinPath [ xdotool xclip curl ]}
    runHook postInstall
  '';

  meta = {
    description = "OpsViewer remote desktop client (RustDesk fork)";
    license = lib.licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "opsviewer";
  };
}
