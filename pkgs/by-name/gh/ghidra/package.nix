{
  stdenv,
  fetchFromGitHub,
  lib,
  callPackage,
  gradle_9,
  makeBinaryWrapper,
  openjdk25,
  unzip,
  makeDesktopItem,
  copyDesktopItems,
  desktopToDarwinBundle,
  xcbuild,
  protobuf_21,
  ghidra-extensions,
  python3,
  python3Packages,
  writeShellApplication,
  nix-update,
}:

let
  gradle = gradle_9;
  openjdk = openjdk25;
  antlrReproducible = callPackage ./antlr-reproducible.nix { inherit openjdk; };
  pkg_path = "$out/lib/ghidra";
  pname = "ghidra";
  version = "12.2";
  protobuf = protobuf_21;

  releaseName = "NIX";
  distroPrefix = "ghidra_${version}_${releaseName}";
  src = fetchFromGitHub {
    owner = "NationalSecurityAgency";
    repo = "Ghidra";
    rev = "Ghidra_${version}_build";
    hash = "sha256-MDoae4arsR6CxE8h1k5tEFiSmQo8D/nOU80X/HxKGtw=";
    # populate values that require us to use git. By doing this in postFetch we
    # can delete .git afterwards and maintain better reproducibility of the src.
    leaveDotGit = true;
    postFetch = ''
      cd "$out"
      commitDate=$(git log -1 --pretty=%ct)
      git rev-parse HEAD > $out/COMMIT
      printf '%s\n' "$commitDate" > $out/SOURCE_DATE_EPOCH
      # Git commit date, e.g. 2026-Sep-11
      date -u -d "@$commitDate" "+%Y-%b-%d" > $out/COMMIT_DATE
      # Git commit date, e.g. 20260911
      date -u -d "@$commitDate" "+%Y%m%d" > $out/COMMIT_DATE_SHORT
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };

  patches = [
    # Use our own protoc binary instead of the prebuilt one
    ./0001-Use-protobuf-gradle-plugin.patch

    # Override installation directory to allow loading extensions
    ./0002-Load-nix-extensions.patch

    # Remove build dates from output filenames for easier reference
    ./0003-Remove-build-datestamp.patch

    # Remove timestamps from generated JavaHelp files
    ./0004-Remove-help-timestamps.patch

    # Normalize archive timestamps
    ./0005-Reproducible-archive-timestamps.patch

    # Normalize PyGhidra source archives
    ./0006-Reproducible-PyGhidra-sdist.patch
  ];

  postPatch = ''
    # Set name of release (eg. PUBLIC, DEV, etc.)
    sed -i -e 's/application\.release\.name=.*/application.release.name=${releaseName}/' Ghidra/application.properties

    # Set build date and git revision
    echo "application.build.date=$(cat COMMIT_DATE)" >> Ghidra/application.properties
    echo "application.build.date.short=$(cat COMMIT_DATE_SHORT)" >> Ghidra/application.properties
    echo "application.revision.ghidra=$(cat COMMIT)" >> Ghidra/application.properties

    # Tells ghidra to use our own protoc binary instead of the prebuilt one.
    tee -a Ghidra/Debug/Debugger-{isf,rmi-trace}/build.gradle <<HERE
    protobuf {
      protoc {
        path = '${protobuf}/bin/protoc'
      }
    }
    HERE

    # Use the reproducible ANTLR tool JAR.
    substituteInPlace Ghidra/Framework/SoftwareModeling/build.gradle \
      --replace-fail \
      'antlr "org.antlr:antlr:3.5.2"' \
      "antlr files('${antlrReproducible}/share/java/antlr-3.5.2.jar')"
  '';

in
stdenv.mkDerivation (finalAttrs: {
  inherit
    pname
    version
    src
    patches
    postPatch
    ;

  # Don't create .orig files if the patch isn't an exact match.
  patchFlags = [
    "--no-backup-if-mismatch"
    "-p1"
  ];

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

  nativeBuildInputs = [
    gradle
    unzip
    makeBinaryWrapper
    copyDesktopItems
    protobuf
    python3
    python3Packages.pip
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xcbuild
    desktopToDarwinBundle
  ];

  dontStrip = true;

  __darwinAllowLocalNetworking = true;

  # fallback to ipv4 during build on darwin to ensure match with sandbox
  # profile rule
  #  https://github.com/anthropics/sandbox-runtime/blob/bcad38810efcc2b7342bbc6ec26d15b7bbbabcfb/src/sandbox/macos-sandbox-utils.ts#L1098-L1115
  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true";
  };

  mitmCache = gradle.fetchDeps {
    inherit pname;
    data = ./deps.json;
  };

  gradleFlags = [
    "-Dorg.gradle.java.home=${openjdk}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # For some reason I haven't been able to figure out yet, ghidra builds for
    # arm64 seems to build the x64 binaries of the decompiler. These fail to
    # build due to trying to link the x64 object files with arm64 stdc++
    # library, which obviously fails.
    #
    # Those binaries are entirely unnecessary anyways, since we're targeting
    # arm64 build here, so let's exclude them from the build.
    "-x"
    "Decompiler:linkSleighMac_x86_64Executable"
    "-x"
    "Decompiler:linkDecompileMac_x86_64Executable"
  ];

  preBuild = ''
    export SOURCE_DATE_EPOCH="$(cat SOURCE_DATE_EPOCH)"
    export LANG=C.UTF-8
    export LC_ALL=C.UTF-8
    export JAVA_TOOL_OPTIONS="-Duser.home=$NIX_BUILD_TOP/home"
    gradle -I gradle/support/fetchDependencies.gradle
  '';

  gradleBuildTask = "buildGhidra";

  installPhase = ''
    runHook preInstall

    mkdir -p "${pkg_path}" "$out/share/applications"

    ZIP=build/dist/$(ls build/dist)
    echo $ZIP
    unzip $ZIP -d ${pkg_path}
    f=("${pkg_path}"/*)
    mv "${pkg_path}"/*/* "${pkg_path}"
    rmdir "''${f[@]}"

    for f in Ghidra/Framework/Gui/src/main/resources/images/GhidraIcon*.png; do
      res=$(basename "$f" ".png" | cut -d"_" -f3 | cut -c11-)
      install -Dm444 "$f" "$out/share/icons/hicolor/''${res}x''${res}/apps/ghidra.png"
    done;
    # improved macOS icon support
    install -Dm444 Ghidra/Framework/Gui/src/main/resources/images/GhidraIcon64.png $out/share/icons/hicolor/32x32@2/apps/ghidra.png

    runHook postInstall
  '';

  postFixup = ''
    mkdir -p "$out/bin"
    ln -s "${pkg_path}/ghidraRun" "$out/bin/ghidra"
    for bin in ${pkg_path}/support/*; do
      if [[ -x $bin ]]; then
        ln -s "$bin" "$out/bin/ghidra-$(basename $bin)"
      fi
    done
    wrapProgram "${pkg_path}/support/launch.sh" \
      --set-default NIX_GHIDRAHOME "${pkg_path}/Ghidra" \
      --prefix PATH : ${lib.makeBinPath [ openjdk ]}
  '';

  passthru = {
    inherit releaseName distroPrefix;
    inherit (ghidra-extensions.override { ghidra = finalAttrs.finalPackage; })
      buildGhidraExtension
      buildGhidraScripts
      ;

    withExtensions = callPackage ./with-extensions.nix { ghidra = finalAttrs.finalPackage; };

    updateScript = lib.getExe (writeShellApplication {
      name = "ghidra-update";
      runtimeInputs = [ nix-update ];
      text = ''
        nix-update --version-regex 'Ghidra_(.*)_build' ghidra
        eval "$(nix-build --no-out-link -A ghidra.mitmCache.updateScript)"
      '';
    });
  };

  meta = {
    changelog = "https://htmlpreview.github.io/?https://github.com/NationalSecurityAgency/ghidra/blob/Ghidra_${finalAttrs.version}_build/Ghidra/Configurations/Public_Release/src/global/docs/ChangeHistory.html";
    description = "Software reverse engineering (SRE) suite of tools";
    mainProgram = "ghidra";
    homepage = "https://ghidra-sre.org/";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # deps
    ];
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      tbaldwin
      roblabla
      vringar
    ];
  };
})
