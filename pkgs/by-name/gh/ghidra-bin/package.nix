{
  stdenv,
  fetchzip,
  lib,
  makeWrapper,
  autoPatchelfHook,
  openjdk25,
  pam,
  makeDesktopItem,
  copyDesktopItems,
  icoutils,
  bashNonInteractive,

  writeShellApplication,
  nix-update,
  curl,
  jq,
  gnused,
}:

let
  openjdk = openjdk25;
  pkg_path = "$out/lib/ghidra";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ghidra";
  version = "12.2";
  versiondate = "20261016";
  src = fetchzip {
    url = "https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_${finalAttrs.version}_build/ghidra_${finalAttrs.version}_PUBLIC_${finalAttrs.versiondate}.zip";
    hash = "sha256-ueJ5zUytJsXR6S3o/s/Qgp+MBWKFKsu3jhWQstTpqeI=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    icoutils
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    pam
    bashNonInteractive # Shebangs of ghidraRun and the support and debugger launcher scripts
  ];

  dontStrip = true;

  desktopItems = [
    (makeDesktopItem {
      name = "ghidra";
      exec = "ghidra";
      icon = "ghidra";
      desktopName = "Ghidra";
      genericName = "Ghidra Software Reverse Engineering Suite";
      categories = [ "Development" ];
      terminal = false;
      startupWMClass = "ghidra-Ghidra";
    })
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "${pkg_path}"
    cp -a * "${pkg_path}"

    icotool -x "${pkg_path}/support/ghidra.ico"
    rm ghidra_4_40x40x32.png
    for f in ghidra_*.png; do
      res=$(basename "$f" ".png" | cut -d"_" -f3 | cut -d"x" -f1-2)
      mkdir -pv "$out/share/icons/hicolor/$res/apps"
      mv "$f" "$out/share/icons/hicolor/$res/apps/ghidra.png"
    done;

    runHook postInstall
  '';

  postFixup = ''
    mkdir -p "$out/bin"
    ln -s "${pkg_path}/ghidraRun" "$out/bin/ghidra"
    ln -s "${pkg_path}/support/analyzeHeadless" "$out/bin/ghidra-analyzeHeadless"

    wrapProgram "${pkg_path}/support/launch.sh" \
      --prefix PATH : ${lib.makeBinPath [ openjdk ]}
  '';

  passthru = {
    updateScript = lib.getExe (writeShellApplication {
      name = "ghidra-bin-update";
      runtimeInputs = [
        curl
        jq
        gnused
        nix-update
      ];

      text = ''
        IFS=$'\n' read -d ''' -r version versiondate < <( \
          curl ''${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} 'https://api.github.com/repos/NationalSecurityAgency/ghidra/releases?per_page=1' | \
            jq -r '(.[0].tag_name | capture("Ghidra_(?<v>.+)_build")).v,
                   (.[0].assets[0].browser_download_url | capture("ghidra_.+_PUBLIC_(?<v>\\d+).zip")).v' \
        ) || true
        sed -i -E \
          -e "s/versiondate = \"[0-9]+\"/versiondate = \"$versiondate\"/" \
          pkgs/by-name/gh/ghidra-bin/package.nix
        nix-update --version "$version" ghidra-bin
      '';
    });
  };

  meta = {
    description = "Software reverse engineering (SRE) suite of tools developed by NSA's Research Directorate in support of the Cybersecurity mission";
    mainProgram = "ghidra";
    homepage = "https://github.com/NationalSecurityAgency/ghidra";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      ck3d
      govanify
      tbaldwin
      mic92
    ];
  };

})
