{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  patchelf,
  desktop-file-utils,
  glibc,
  versionCheckHook,

  # Runtime libraries
  llvmPackages,
  vulkan-loader,
  libglvnd,
  wayland,
  libxkbcommon,
  libx11,
  libxcb,
  libxcb-util,
  libxcb-cursor,
  libxcb-image,
  libxcb-keysyms,
  libxcb-render-util,
  libxcb-wm,
  libxcursor,
  libxrandr,
  libxi,
  libxext,
  libxrender,
  libxfixes,
  fontconfig,
  freetype,
  openssl,
  zlib,
  alsa-lib,
}:

let
  runtimeLibs = [
    stdenv.cc.cc.lib
    llvmPackages.libunwind
    vulkan-loader
    libglvnd
    wayland
    libxkbcommon
    libx11
    libxcb
    libxcb-util
    libxcb-cursor
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-wm
    libxcursor
    libxrandr
    libxi
    libxext
    libxrender
    libxfixes
    fontconfig
    freetype
    openssl
    zlib
    alsa-lib
  ];
  runtimeLibraryPath = lib.makeLibraryPath runtimeLibs;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "zed-delta";
  version = "0.33.0";

  src =
    finalAttrs.passthru.sources.${stdenvNoCC.hostPlatform.system}
      or (throw "zed-delta: unsupported system: ${stdenvNoCC.hostPlatform.system}");

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    patchelf
  ];

  nativeInstallCheckInputs = [
    desktop-file-utils
    glibc.bin
    versionCheckHook
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  # Generic fixup would shrink RPATHs needed by dlopen'd libraries.
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    appDir="$out/opt/delta"
    mkdir -p "$appDir" "$out/bin" "$out/share/applications"
    cp -a . "$appDir/"
    chmod -R u+w "$appDir"

    # Drop the bundled shared libraries (libunwind, libxcb, libxkbcommon, and
    # their dependencies) in favor of the Nixpkgs copies in runtimeLibs.
    # Nixpkgs' libxkbcommon also embeds the matching xkeyboard-config store
    # path, whereas the bundled build expects /usr/share/X11/xkb.
    rm -rf "$appDir/lib"

    rpath="${runtimeLibraryPath}"
    find "$appDir" -type f \( -perm -0100 -o -name '*.so' -o -name '*.so.*' \) -print0 |
    while IFS= read -r -d "" elf; do
      if patchelf --print-rpath "$elf" >/dev/null 2>&1; then
        patchelf --set-rpath "$rpath" "$elf"
        if patchelf --print-interpreter "$elf" >/dev/null 2>&1; then
          patchelf --set-interpreter "${stdenv.cc.bintools.dynamicLinker}" "$elf"
        fi
      fi
    done

    # Transitive dlopen calls (including the Vulkan ICD chain) also need
    # LD_LIBRARY_PATH, not only the executable's RPATH.
    makeWrapper "$appDir/bin/delta" "$out/bin/delta" \
      --prefix LD_LIBRARY_PATH : "${runtimeLibraryPath}" \
      --set DELTA_UPDATE_EXPLANATION \
        "Delta is managed by Nix; update Nixpkgs to install a newer release."
    if [ -x "$appDir/bin/delta-app" ]; then
      makeWrapper "$appDir/bin/delta-app" "$out/bin/delta-app" \
        --prefix LD_LIBRARY_PATH : "${runtimeLibraryPath}" \
        --set DELTA_UPDATE_EXPLANATION \
          "Delta is managed by Nix; update Nixpkgs to install a newer release."
    fi

    cp -a "$appDir/share/icons" "$out/share/icons"

    # Route legacy app entries through the CLI so URLs reach the app.
    # CLI entries already carry the arguments appropriate to their release.
    for desktopFile in "$appDir"/share/applications/*.desktop; do
      output="$out/share/applications/$(basename "$desktopFile")"
      if grep -q '^Exec=delta-app ' "$desktopFile"; then
        substitute "$desktopFile" "$output" \
          --replace-fail "Exec=delta-app " "Exec=delta open "
      else
        install -Dm644 "$desktopFile" "$output"
      fi
    done

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    desktop-file-validate "$out/share/applications/"*.desktop
    grep -F "DELTA_UPDATE_EXPLANATION" "$out/bin/delta"
    if [ -x "$out/bin/delta-app" ]; then
      grep -F "DELTA_UPDATE_EXPLANATION" "$out/bin/delta-app"
      for desktopFile in "$out"/share/applications/*.desktop; do
        grep -Fx "Exec=delta open %U" "$desktopFile"
      done
    fi

    find "$out/opt/delta" -type f \( -perm -0100 -o -name '*.so' -o -name '*.so.*' \) -print0 |
    while IFS= read -r -d "" elf; do
      if patchelf --print-rpath "$elf" >/dev/null 2>&1; then
        ldd "$elf"
      fi
    done > ldd.log

    if grep -q 'not found' ldd.log; then
      echo "unresolved shared-library dependencies remain" >&2
      exit 1
    fi
    grep -F "${lib.getLib libxkbcommon}/lib/libxkbcommon.so.0" ldd.log
    grep -F "${lib.getLib libxkbcommon}/lib/libxkbcommon-x11.so.0" ldd.log
    grep -F "${lib.getLib llvmPackages.libunwind}/lib/libunwind.so.1" ldd.log

    runHook postInstallCheck
  '';

  passthru = {
    sources = {
      aarch64-linux = fetchurl {
        url = "https://releases.delta.dev/releases/stable/${finalAttrs.version}/delta-linux-aarch64.tar.gz";
        hash = "sha256-4Gxv9RrEF9BRUrLr+0QKLBcvyp1QYVH7iXU8Rz6o86I=";
      };
      x86_64-linux = fetchurl {
        url = "https://releases.delta.dev/releases/stable/${finalAttrs.version}/delta-linux-x86_64.tar.gz";
        hash = "sha256-lZADQhEOUdw2aoD2AzhtepsNyj1Lz11h8A31sk9JM/A=";
      };
    };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Collaborative AI coding app and CLI";
    homepage = "https://delta.dev";
    downloadPage = "https://delta.dev/download";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ rachalaraj ];
    mainProgram = "delta";
    platforms = lib.attrNames finalAttrs.passthru.sources;
  };
})
