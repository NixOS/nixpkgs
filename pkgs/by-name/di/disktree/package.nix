{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  desktop-file-utils,
  makeBinaryWrapper,
  writableTmpDirAsHomeHook,
  util-linux,
  fontconfig,
  freetype,
  libGL,
  libxcb,
  libxkbcommon,
  openssl,
  vulkan-loader,
  wayland,
  gitMinimal,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "disktree";
  version = "1.5.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tobi";
    repo = "disktree";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9nwtw2Nho8PbSnClO/FHfRk1KrZq9NWU31pOVBefzxE=";
  };

  cargoHash = "sha256-DtF6JpdkwyqvsnC8WDapMjzRYKlKixr89SFhchnNKe0=";

  nativeBuildInputs = [
    pkg-config
    desktop-file-utils
    makeBinaryWrapper
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    fontconfig
    freetype
    libGL
    libxcb
    libxkbcommon
    openssl
    vulkan-loader
    wayland
  ];

  cargoBuildFlags = [ "--package=disktree-app" ];
  # `disktree-core` tests call `rustix::process::geteuid`, whose `process`
  # feature is enabled through workspace feature unification with `disktree-app`.
  cargoTestFlags = [
    "--package=disktree-app"
    "--package=disktree-core"
  ];
  checkFlags = [
    # `finish_scan` asserts `is_indexing` is still true, which races when the
    # background scan finishes before the test polls it.
    "--skip=tests::enter_in_the_focused_volume_picker_scans_the_selected_root"
    # Asserts a file's allocated size right after writing it; on ZFS builders
    # st_blocks lags until the txg commits, so it reads 512. The fsync added
    # upstream in tobi/disktree#109 doesn't change that.
    "--skip=scan::tests::disk_usage_is_whole_allocation_units"
  ];
  nativeCheckInputs = [ util-linux ];

  postInstall = ''
    install -Dm644 assets/disktree.svg \
      "$out/share/icons/hicolor/scalable/apps/disktree.svg"
    install -d "$out/share/applications"
    substitute packaging/disktree.desktop.in \
      "$out/share/applications/disktree.desktop" \
      --replace-fail '@BINDIR@' "$out/bin" \
      --replace-fail '@VERSION@' '${finalAttrs.version}'
    desktop-file-validate "$out/share/applications/disktree.desktop"
  '';

  postFixup = ''
    patchelf "$out/bin/disktree" --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    }
    wrapProgram "$out/bin/disktree" \
      --prefix PATH : ${lib.makeBinPath [ gitMinimal ]}
  '';

  meta = {
    description = "Disk usage treemap for finding and removing files";
    homepage = "https://github.com/tobi/disktree";
    changelog = "https://github.com/tobi/disktree/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      domenkozar
      kleinbem
    ];
    mainProgram = "disktree";
    platforms = lib.platforms.linux;
  };
})
