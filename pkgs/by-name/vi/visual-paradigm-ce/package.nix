{
  lib,
  stdenv,
  fetchurl,
  copyDesktopItems,
  makeDesktopItem,
  openjdk11,
  writeScript,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "visual-paradigm-ce";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "18.1.20261201";
=======
<<<<<<< HEAD
  version = "18.1.20261201";
=======
  version = "18.1.20261211";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "18.1.20261211";
=======
  version = "18.1.20261201";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src =
    let
      splitted = lib.versions.splitVersion finalAttrs.version;
      majorMinor = builtins.concatStringsSep "." (lib.dropEnd 1 splitted);
      suffix = lib.last splitted;
    in
    fetchurl {
      url = "https://eu10-dl.visual-paradigm.com/visual-paradigm/vpce${majorMinor}/${suffix}/Visual_Paradigm_CE_${
        builtins.replaceStrings [ "." ] [ "_" ] majorMinor
      }_${suffix}_Linux64_InstallFree.tar.gz";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-AbNqUCGDx8rF/umlZ1+G42pE6L0XyCj60KkBocxngCc=";
=======
<<<<<<< HEAD
      hash = "sha256-AbNqUCGDx8rF/umlZ1+G42pE6L0XyCj60KkBocxngCc=";
=======
      hash = "sha256-iV5oLJoEo0ozbfLV8WZTXSHje9oGRNaoLFeF7S4V3cM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-iV5oLJoEo0ozbfLV8WZTXSHje9oGRNaoLFeF7S4V3cM=";
=======
      hash = "sha256-AbNqUCGDx8rF/umlZ1+G42pE6L0XyCj60KkBocxngCc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

  passthru.updateScript = writeScript "update-visual-paradigm-ce" ''
    #!/usr/bin/env nix-shell
    #!nix-shell -i bash -p curl gnused common-updater-scripts

    set -eu -o pipefail

    version="$(curl -Ls -o /dev/null -w %{url_effective} https://www.visual-paradigm.com/downloads/vpce/checksum.html | sed -E 's#.*/vpce([0-9]+\.[0-9]+)/([0-9]+)/.*#\1.\2#')"

    update-source-version visual-paradigm-ce "$version"
  '';

  nativeBuildInputs = [
    copyDesktopItems
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "visualparadigm";
      desktopName = "Visual Paradigm";
      exec = "Visual_Paradigm %f";
      icon = "vpuml";
    })
    (makeDesktopItem {
      name = "visualparadigmproductselector";
      desktopName = "Visual Paradigm Product Selector";
      exec = "Visual_Paradigm_Product_Selector";
      icon = "ProductSelector";
    })
    (makeDesktopItem {
      name = "visualparadigmshapeeditor";
      desktopName = "Visual Paradigm Shape Editor";
      exec = "Visual_Paradigm_Shape_Editor";
      icon = "vpuml";
    })
  ];

  installPhase = ''
    runHook preInstall

    install -D Application/resources/vpuml.png $out/share/icons/hicolor/512x512/apps/vpuml.png
    install -D Application/resources/ProductSelector.png $out/share/icons/hicolor/512x512/apps/ProductSelector.png

    mkdir -p $out/{bin,share/visual-paradigm-ce}
    mv {Application,.install4j} $out/share/visual-paradigm-ce/

    for bin in Visual_Paradigm Visual_Paradigm_Product_Selector Visual_Paradigm_Shape_Editor; do
      substituteInPlace $out/share/visual-paradigm-ce/Application/bin/$bin \
        --replace-fail '# INSTALL4J_JAVA_HOME_OVERRIDE=' "INSTALL4J_JAVA_HOME_OVERRIDE=${openjdk11}" \
        --replace-fail 'app_home=../../' "app_home=${placeholder "out"}/share/visual-paradigm-ce"
      ln -s $out/share/visual-paradigm-ce/Application/bin/$bin $out/bin/
    done

    runHook postInstall
  '';

  meta = {
    description = "All-in-one UML CASE tool for software development";
    homepage = "https://www.visual-paradigm.com/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ dvdznf ];
    platforms = lib.platforms.linux;
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode
    ];
    mainProgram = "Visual_Paradigm";
  };
})
