{ lib
, stdenvNoCC
, fetchurl
, brotli
, buildFHSEnv
, makeDesktopItem
}:

let
  source = lib.importJSON ./sources.json;

  meta = {
    description = "Discord Phoenix, the Rust rewrite of the Discord desktop client";
    homepage = "https://discord.com/";
    license = lib.licenses.unfree;
    mainProgram = "discord-phoenix";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "discord-phoenix-unwrapped";
    inherit (source) version;

    src = fetchurl { inherit (source) url hash; };

    nativeBuildInputs = [ brotli ];
    dontUnpack = true;
    # Prebuilt CEF payload runs inside the FHS env; leave the binaries untouched.
    dontFixup = true;

    # The distro is a brotli tar with everything under `files/`.
    installPhase = ''
      runHook preInstall
      mkdir -p $out/opt/discord-phoenix
      brotli -d < $src | tar xf - --strip-components=1 -C $out/opt/discord-phoenix
      runHook postInstall
    '';

    inherit meta;
  };

  desktopItem = makeDesktopItem {
    name = "discord-phoenix";
    desktopName = "Discord Phoenix";
    genericName = "Internet Messenger";
    comment = "Discord's Rust desktop client (early access)";
    exec = "discord-phoenix %U";
    icon = "discord";
    categories = [ "Network" "InstantMessaging" ];
  };
in
buildFHSEnv {
  pname = "discord-phoenix";
  inherit (source) version;

  # Mirrors nixpkgs' Discord FHS set plus what libcef.so and friends link against.
  targetPkgs = pkgs: with pkgs; [
    (lib.getLib stdenv.cc.cc)
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libappindicator
    libdbusmenu
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    libuuid
    libva
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxtst
    nspr
    nss
    pango
    pciutils
    pipewire
    systemdLibs
    vulkan-loader
    wayland
  ];

  runScript = "${unwrapped}/opt/discord-phoenix/bin/discord-phoenix";

  extraInstallCommands = ''
    install -Dm644 ${desktopItem}/share/applications/discord-phoenix.desktop \
      -t $out/share/applications
  '';

  passthru = { inherit unwrapped; };
  inherit meta;
}
