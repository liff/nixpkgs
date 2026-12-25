{
  lib,
  stdenv,
  requireFile,
  curl,
  alsa-lib,
  fontconfig,
  freetype,
  libglvnd,
  autoPatchelfHook,
  copyDesktopItems,
  makeDesktopItem,
}:

let
  archDir =
    {
      "x86_64-linux" = "x86-64bit";
      "aarch64-linux" = "arm-64bit";
    }
    .${stdenv.hostPlatform.system};
in
stdenv.mkDerivation (finalAttrs: {
  pname = "airteq";
  version = "1.1.0";

  src = requireFile {
    name = "airteq_setup_v${lib.strings.replaceString "." "" finalAttrs.version}.tar.xz";
    url = "https://www.modartt.com/user_area?tab=downloads";
    hash = "sha256-6SQj6YXgzcKL0Q5lFz9QLVd5JcwaEf1paXGbE3ILqzE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    curl
    alsa-lib
    fontconfig
    freetype
    libglvnd
  ];

  installPhase = ''
    runHook preInstall

    mkdir --parents $out/bin $out/lib/{lv2,vst3} $out/share/doc

    mv ${archDir}/*.lv2 $out/lib/lv2
    mv ${archDir}/*.vst3 $out/lib/vst3
    mv ${archDir}/Airteq $out/bin/

    mv Documentation $out/share/doc/airteq
    mv Licence.rtf README_LINUX.txt $out/share/doc/airteq/

    install -Dm644 ${./airteq.png} $out/share/icons/hicolor/256x256/apps/airteq.svg

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = finalAttrs.pname;
      exec = ''"${finalAttrs.meta.mainProgram}"'';
      desktopName = finalAttrs.meta.mainProgram;
      icon = "airteq";
      comment = finalAttrs.meta.description;
      categories = [
        "AudioVideo"
        "Audio"
        "Recorder"
      ];
      startupNotify = false;
      startupWMClass = "Airteq";
    })
  ];

  meta = {
    homepage = "https://www.modartt.com/airteq";
    description = "A physically modelled sound design instrument for evolving textures, cinematic atmospheres and expressive sonic exploration.";
    license = lib.licenses.unfree;
    mainProgram = "Airteq";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    maintainers = with lib.maintainers; [
      liff
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
