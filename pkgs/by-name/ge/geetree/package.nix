{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  libgcc,
  libglvnd,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "geetree";
  version = "0.10.0";

  src = fetchurl {
    url = "https://github.com/cmzy/geetree/releases/download/v${finalAttrs.version}/GeeTree_amd64.deb";
    hash = "sha256-3ZHAWcOL+pfSJAR8aFf+3h/NSQz92PKv6/EXznWEPqs=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];

  buildInputs = [
    libgcc.lib
    libxcb
    libxkbcommon
  ];

  runtimeDependencies = [
    libglvnd
    vulkan-loader
    wayland
  ];

  installPhase = ''
    runHook preInstall
    cp -a usr/. $out/
    runHook postInstall
  '';

  stripAllList = [ "bin" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Git client for very large repositories, written in Rust with GPUI";
    homepage = "https://geetree.app";
    downloadPage = "https://github.com/cmzy/geetree/releases";
    license = lib.licenses.unfreeRedistributable;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ zendo ];
    mainProgram = "geetree";
  };
})
