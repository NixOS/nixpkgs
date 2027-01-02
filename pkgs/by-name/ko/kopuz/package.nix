{
  lib,
  rustPlatform,
  fetchFromGitHub,
  callPackage,
  pkg-config,
  makeWrapper,
  rust-jemalloc-sys,
  wayland,
  vulkan-loader,
  libxcb,
  libxkbcommon,
  libx11,
  fontconfig,
  freetype,
}:

let
  gpuiLibs = [
    wayland
    vulkan-loader
    libxcb
    libxkbcommon
    libx11
    fontconfig
    freetype
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kopuz";
  version = "1.2.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Kopuz-org";
    repo = "kopuz";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VmswLBHBJTw5jcr5i8nPume+AzConPli1L+Lzpks8Iw=";
  };

  cargoRoot = "apps/kopuz";
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoHash = "sha256-bTwtWgvBSHTYTVv3Nb9N0eVVcKZefFjhk9u06lWf5MM=";

  postPatch = ''
    bash scripts/pin-frontend.sh --no-lock apps/kopuz ${finalAttrs.version}
  '';

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [ rust-jemalloc-sys ] ++ gpuiLibs;

  cargoBuildFlags = [
    "-p"
    "kopuz"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  postInstall = ''
    ln -s ${finalAttrs.passthru.kopuzd}/bin/{kopuzd,kopuzctl} $out/bin/
    mkdir -p $out/share
    ln -s ${finalAttrs.passthru.kopuzd}/share/systemd $out/share/systemd

    install -Dm644 data/moe.kopuz.kopuz.desktop $out/share/applications/moe.kopuz.kopuz.desktop
    substituteInPlace $out/share/applications/moe.kopuz.kopuz.desktop \
      --replace-fail "Exec=kopuz" "Exec=$out/bin/kopuz"
    install -Dm644 data/moe.kopuz.kopuz.metainfo.xml $out/share/metainfo/moe.kopuz.kopuz.metainfo.xml
    install -Dm644 apps/kopuz/assets/logo.svg \
      $out/share/icons/hicolor/scalable/apps/moe.kopuz.kopuz.svg

    wrapProgram $out/bin/kopuz --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath gpuiLibs}
  '';

  passthru.kopuzd = callPackage ./kopuzd.nix { kopuz = finalAttrs.finalPackage; };

  meta = {
    description = "Fast, modern music player with Jellyfin and local library support";
    homepage = "https://github.com/Kopuz-org/kopuz";
    changelog = "https://github.com/Kopuz-org/kopuz/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.eupl12;
    maintainers = with lib.maintainers; [
      temidaradev
      NotAShelf
    ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    mainProgram = "kopuz";
  };
})
