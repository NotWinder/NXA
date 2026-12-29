{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, wrapGAppsHook3
, cairo
, dbus
, diffutils
, ffmpeg
, gdk-pixbuf
, glib
, glib-networking
, gst_all_1
, gtk3
, libayatana-appindicator
, makeWrapper
, libsoup_3
, webkitgtk_4_1
}:

stdenv.mkDerivation rec {
  pname = "prism-download-manager";
  version = "1.4.4";

  src = fetchurl {
    url = "https://github.com/FortoGraphy/prism-download-manager/releases/download/v${version}/Prism_${version}_amd64.deb";
    hash = "sha256-MVibnFz7QP9QGNrahCdpt/o4dRqcRgYnfMBAsVeLWHs=";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook makeWrapper wrapGAppsHook3 ];

  buildInputs = [
    cairo
    dbus
    gdk-pixbuf
    glib
    glib-networking
    gtk3
    libsoup_3
    webkitgtk_4_1
    stdenv.cc.cc.lib
  ] ++ (with gst_all_1; [ gstreamer gst-plugins-base gst-plugins-good ]);

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r usr/bin usr/lib usr/share $out/

    runHook postInstall
  '';

  # Only the app is wrapped: it copies the native host out of the store.
  dontWrapGApps = true;

  # APPIMAGE makes Prism register this stable path, not a store path, for
  # autostart and the browser host. The host copy is only replaced by Prism when
  # its size changes, so drop it here when the contents differ.
  postFixup = ''
    wrapProgramShell $out/bin/prism \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]} \
      --suffix PATH : ${lib.makeBinPath [ ffmpeg ]} \
      --set APPIMAGE /run/current-system/sw/bin/prism \
      --run 'host="''${XDG_DATA_HOME:-$HOME/.local/share}/prism/bin/prism-native-host"' \
      --run "${diffutils}/bin/cmp -s $out/bin/prism-native-host \"\$host\" || rm -f \"\$host\""
  '';

  meta = {
    description = "Multi-connection download manager with browser integration";
    homepage = "https://github.com/FortoGraphy/prism-download-manager";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "prism";
  };
}
