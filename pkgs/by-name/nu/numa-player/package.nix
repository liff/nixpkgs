{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,

  fontconfig,
  freetype,
  harfbuzz,
  cairo,
  pango,
  curl,
  alsa-lib,

  zlib,
  expat,
  nghttp3,
  libpng,
  brotli,
  libjack2,
  pipewire,

  libX11,
  libXext,
  libXcursor,
  libXinerama,
  libXrandr,
  libXtst,
  libxcb,
  libxcb-util,
  libxcb-wm,
  libxkbcommon,
  libglvnd,
  vulkan-loader,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "numa-player";
  version = "3.0.2";

  src = fetchurl {
    url = "https://downloads.studiologic-music.com/installers/numaplayer/NumaPlayer_${finalAttrs.version}.deb";
    hash = "sha256-nwSfE3sLod8ML/7vHfcUgr7uqcicpAliE2g5kmOcjZI=";
  };

  __structuredAttrs = true;
  __strictDeps = true;

  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
  ];

  runtimeDependencies = [
    zlib
    expat
    nghttp3
    libpng
    brotli
    # libjack2
    pipewire.jack

    libX11
    libXext
    libXcursor
    libXinerama
    libXrandr
    libXtst
    libxcb
    libxcb-util
    libxcb-wm
    libxkbcommon

    harfbuzz
    cairo
    pango

    libglvnd
    vulkan-loader
    wayland
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    curl
    fontconfig
    freetype
    alsa-lib
  ];

  installPhase = ''
    mkdir --parents $out

    mv usr/* $out/

    substituteInPlace "$out/share/applications/Numa Player.desktop" \
      --replace-fail "/usr/bin/" "" \
      --replace-fail "Icon=/usr/share/icons/hicolor/256x256/apps/NumaPlayer.png" "Icon=NumaPlayer"
  '';

  meta = {
    homepage = "https://www.studiologic-music.com/products/numaplayer/";
    description = "Virtual instrument and a companion to SL keyboards";
    license = lib.licenses.unfree;
    mainProgram = "Numa Player";
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [ liff ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
