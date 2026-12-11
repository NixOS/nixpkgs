{
  fetchurl,
  libarchive,
  lib,
  stdenvNoCC,
  nix-update-script,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "omniwm";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.9.0";

  src = fetchurl {
    url = "https://github.com/OmniNull/OmniWM/releases/download/v${finalAttrs.version}/OmniWM-v${finalAttrs.version}.zip";
    hash = "sha256-yASw8mAXBvRs58Ue3xcy1Kjh4R0INDnNnsOZqyqCkVc=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.9.5";

  src = fetchurl {
    url = "https://github.com/OmniNull/OmniWM/releases/download/v${finalAttrs.version}/OmniWM-v${finalAttrs.version}.zip";
    hash = "sha256-f7HbyJ6BhFk+6u7UY2YZU7uaQ2Gq/Kvq+9B3i5IZJC4=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "0.9.0";

  src = fetchurl {
    url = "https://github.com/OmniNull/OmniWM/releases/download/v${finalAttrs.version}/OmniWM-v${finalAttrs.version}.zip";
    hash = "sha256-yASw8mAXBvRs58Ue3xcy1Kjh4R0INDnNnsOZqyqCkVc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "OmniWM.app";

  __structuredAttrs = true;
  strictDeps = true;

  # Using bsdtar instead of unzip as unzip breaks .app codesigning.
  # Unpack using bsdtar before installation instead.
  unpackCmd = # bash
    ''bsdtar -xf "$curSrc"'';

  nativeBuildInputs = [ libarchive ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications/OmniWM.app"
    cp -r . "$out/Applications/OmniWM.app"

    # Symlink executables to bin
    mkdir -p "$out/bin"
    ln -s "$out/Applications/OmniWM.app/Contents/MacOS/OmniWM" "$out/bin/OmniWM"
    ln -s "$out/Applications/OmniWM.app/Contents/MacOS/omniwmctl" "$out/bin/omniwmctl"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  # No version checks are possible as `omniwmctl version` expects a running OmniWM instance with IPC enabled.

  meta = {
    description = "MacOS Niri and Hyprland inspired tiling window manager";
    homepage = "https://github.com/OmniNull/OmniWM";
    license = lib.licenses.gpl2Only;
    mainProgram = "OmniWM";
    platforms = [ "aarch64-darwin" ];
    maintainers = with lib.maintainers; [
      iamppborah
      mmfallacy
      samiser
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
