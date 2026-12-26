{ lib
, stdenv
, libxcb-cursor
, libxcb-image
, libxcb-keysyms
, libxcb-render-util
, libxcb-wm
, requireFile
, dpkg
, autoPatchelfHook
, acl
, alsa-lib
, dbus
, procps
, fontconfig
, freetype
, glib
, harfbuzz
, icu
, libcap_ng
, libdrm
, libGL
, libnl
, libsecret
, libxkbcommon
, libxml2
, libxcb
, nftables
, openssl
, wayland
, zlib
, zstd
}:

stdenv.mkDerivation rec {
  pname = "windscribe";
  version = "2.25.8";

  # windscribe.com blocks scripted downloads. Fetch the .deb in a browser, then
  # `nix-store --add-fixed sha256 windscribe_2.25.8_amd64.deb` to add it to the store.
  src = requireFile {
    name = "windscribe_${version}_amd64.deb";
    sha256 = "sha256-JYkLk1dsdTOF5UlUj2DdJ9Jwdo0EfRzSwPpVBhnQ5ks=";
    message = "Download windscribe_${version}_amd64.deb from https://windscribe.com/download/linux and run: nix-store --add-fixed sha256 <file>";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook ];

  buildInputs = [
    acl
    alsa-lib
    dbus
    fontconfig
    freetype
    glib
    harfbuzz
    icu
    libcap_ng
    libdrm
    libGL
    libnl
    libsecret
    libxkbcommon
    libxml2
    libxcb
    nftables
    openssl
    wayland
    libxcb-cursor
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-wm
    zlib
    zstd
    stdenv.cc.cc.lib
  ];

  # Qt loads libdbus at runtime; without it the GUI segfaults on startup. This
  # must be an RPATH, as the setgid app ignores LD_LIBRARY_PATH.
  runtimeDependencies = [ (lib.getLib dbus) ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt $out/bin $out/share $out/lib/systemd/system
    cp -r opt/windscribe $out/opt/windscribe
    cp -r usr/share/icons usr/share/applications $out/share/
    cp usr/lib/systemd/system/windscribe-helper.service $out/lib/systemd/system/
    cp -r etc $out/etc
    substituteInPlace $out/etc/windscribe/autostart/windscribe.desktop \
      --replace-fail "/opt/windscribe/Windscribe" "/run/wrappers/bin/windscribe"

    substituteInPlace $out/share/applications/windscribe.desktop \
      --replace-fail "/opt/windscribe/Windscribe" "/run/wrappers/bin/windscribe"

    # The CLI would start the app without the setgid wrapper, so start it first.
    cat > $out/bin/windscribe-cli <<'EOF'
    #!${stdenv.shell}
    case "''${1-}" in
      "" | help | -h | --help | -v | --version) ;;
      *)
        if ! ${procps}/bin/pgrep -x Windscribe >/dev/null; then
          systemd-run --user --collect --quiet /run/wrappers/bin/windscribe
          sleep 3
        fi
        ;;
    esac
    exec /opt/windscribe/windscribe-cli "$@"
    EOF
    chmod +x $out/bin/windscribe-cli

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath $out/opt/windscribe/lib
  '';

  meta = {
    description = "Windscribe VPN client (GUI, CLI and helper daemon)";
    homepage = "https://windscribe.com";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "windscribe";
  };
}
