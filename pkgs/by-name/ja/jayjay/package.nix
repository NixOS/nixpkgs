{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeBinaryWrapper,
  fontconfig,
  freetype,
  libxkbcommon,
  vulkan-loader,
  libGL,
  stdenv,
  wayland,
  libx11,
  libxcb,
  git,
  jujutsu,
  writableTmpDirAsHomeHook,
  makeFontsConf,
  dejavu_fonts,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jayjay";
  version = "0.3.25";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hewigovens";
    repo = "jayjay";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5mhxkPQcBs9IZI519blQEoTVtBz19l1FJv1bCjiL5Ww=";
  };

  cargoHash = "sha256-2hdaClP8QdAGy73fJ73SmjJtgUwPdrPhtYD2N5FqzmE=";

  # Skip jayjay-uniffi, which only provides bindings for the macOS SwiftUI app
  cargoBuildFlags = [
    "-p"
    "jayjay-cli"
    "-p"
    "jayjay-gpui"
  ];

  postPatch = ''
    substituteInPlace crates/jayjay-core/src/repo/command_process/tests.rs \
      --replace-fail '"/usr/bin/true"' '"true"'

    substituteInPlace crates/jayjay-core/src/repo/platform/unix.rs \
      --replace-fail '"/usr/bin",' '"${git}/bin",' \
      --replace-fail '"/bin",' '"${jujutsu}/bin",'

    # This test's child process uses an isolated config with an FHS font path
    substituteInPlace shell/gpui/src/app/fonts/platform/fontconfig.rs \
      --replace-fail '<dir>/usr/share/fonts</dir>' \
        "<dir>${dejavu_fonts}/share/fonts</dir>"

    # GPUI UI tests locate elements through debug selectors, which GPUI only
    # records with debug_assertions, so they cannot pass in release-mode checks
    # https://github.com/zed-industries/zed/issues/65611
    rm -r shell/gpui/tests/gpui
  '';

  nativeBuildInputs = [
    pkg-config
    makeBinaryWrapper
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    fontconfig
    freetype
    libxkbcommon
    vulkan-loader
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wayland
    libx11
    libxcb
  ];

  nativeCheckInputs = [
    git
    jujutsu
    writableTmpDirAsHomeHook
  ];

  checkFlags = [
    # GPUI only records debug selectors with debug_assertions, see postPatch
    "--skip=diff::markdown_diff::blocks::tests::code_block_lines_fit_the_code_size_when_interface_text_is_smaller"
    "--skip=ui::app_menu::tests::menu_item_click_dispatches_its_action"
    "--skip=ui::app_menu::tests::menu_bar_menus_open_under_their_title"
  ];

  preCheck = ''
    # Default code font detection is tested against the system monospace and sans-serif faces
    export FONTCONFIG_FILE=${
      makeFontsConf {
        fontDirectories = [ dejavu_fonts ];
        # The sandbox has no /etc/fonts/conf.d, which defines the generic family aliases
        includes = [ "${fontconfig.out}/etc/fonts/conf.d" ];
      }
    }
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 shell/gpui/linux/dev.hewig.JayJay.desktop -t $out/share/applications
    install -Dm644 shell/gpui/linux/dev.hewig.JayJay.metainfo.xml -t $out/share/metainfo
    install -Dm644 docs/icon.svg $out/share/icons/hicolor/scalable/apps/dev.hewig.JayJay.svg
  '';

  postFixup = ''
    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf $out/bin/jayjay-gpui --add-rpath ${
        lib.makeLibraryPath [
          libGL
          vulkan-loader
          wayland
        ]
      }
    ''}
    for bin in $out/bin/*; do
      wrapProgram $bin --suffix PATH : ${
        lib.makeBinPath [
          git
          jujutsu
        ]
      }
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "GUI and CLI for the Jujutsu version control system";
    homepage = "https://github.com/hewigovens/jayjay";
    changelog = "https://github.com/hewigovens/jayjay/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      asl20 # crates/
      bsl11 # shell/ (GUI)
    ];
    maintainers = with lib.maintainers; [ rpqt ];
    platforms = lib.platforms.linux;
    mainProgram = "jayjay";
  };
})
