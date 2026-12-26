{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  just,
  libcosmicAppHook,
  autoAddDriverRunpath,
  nix-update-script,
  makeFontsConf,
  open-sans,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cosmic-ext-applet-minimon";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "cosmic-ext-orbit";
    repo = "cosmic-ext-applet-minimon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gujXyzoaCv6BhyhxNTog+b32jkm/E05rSmvBkGg+zxM=";
  };

  cargoHash = "sha256-xQwNOjB6nL4dmcsEDsXliMhnhAa2Bv1ZUInhiOINE3g=";

  nativeBuildInputs = [
    just
    libcosmicAppHook
    autoAddDriverRunpath # for GPU monitoring
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  preCheck = ''
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ open-sans ]; }}
  ''; # Layout test gets 136px instead of 144px in the sandbox (fonts?)

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "bin-src"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/cosmic-ext-applet-minimon"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/cosmic-ext-orbit/cosmic-ext-applet-minimon/releases/tag/v${finalAttrs.version}";
    description = "COSMIC applet for displaying CPU/Memory/Network/Disk/GPU usage in the Panel or Dock";
    homepage = "https://github.com/cosmic-ext-orbit/cosmic-ext-applet-minimon";
    license = lib.licenses.gpl3Only;
    mainProgram = "cosmic-ext-applet-minimon";
    maintainers = with lib.maintainers; [ HeitorAugustoLN ];
    platforms = lib.platforms.linux;
  };
})
