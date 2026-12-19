{
  lib,
  stdenv,
  rustPlatform,
  rustc,
  fetchFromGitHub,
  pkg-config,
  patchelf,
  versionCheckHook,
  vulkan-loader,
  libxkbcommon,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  wayland,
  dbus,
  aws-lc,
  craft-fonts,
  craft-i18n,

  nix-update-script,
  xcbuild,
  rcodesign,
}:

let
  # Loaded with dlopen by winit, wgpu and rfd (libdbus, for the file dialogs).
  runtimeDeps = [
    libxkbcommon
    libx11
    libxcb
    libxcursor
    libxi
    libxrandr
    wayland
    vulkan-loader
    dbus
  ];

  # harfbuzz-subset-sys compiles HarfBuzz from `../../src` (the repo root, two
  # levels above the crate), but cargo vendor only copies the crate directory.
  # Keep this in sync with the harfbuzz rev in Cargo.lock.
  harfbuzzSrc = fetchFromGitHub {
    owner = "storytold";
    repo = "harfbuzz";
    rev = "f32ed1e548eaa8852bff47e49a90629a013a2faa";
    hash = "sha256-PlEbAy24wV10hgRVj5hNVA+x9f6nR6ltWKOPC2LTDZw=";
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wordcraft";
  version = "0.21.0";

  __structuredAttrs = true;
  strictDeps = true;

  env = {
    CRAFT_FONTS_DIR = craft-fonts;
    CRAFT_FONTS_REQUIRED = "1";
    CRAFT_I18N_DIR = craft-i18n;
    CRAFT_I18N_REQUIRED = "1";
  };

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "wordcraft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Qos4vrmK4DX8ZWrdjS/Y64/DbUxWjj3WgOE62qlUkg8=";
  };

  cargoHash = "sha256-a58tG5ymz3kNeEwjGXchuc43pWskIN+MD/ToOCoy9Rw=";

  postPatch = ''
    # [[patch.unused]] entries in Cargo.toml (egui forks, hayro) break cargo --offline in the sandbox.
    sed -i -E '/^(egui_demo_lib|egui_inspection|egui_system_font_provider|hayro) = /d' Cargo.toml

    # The vendored harfbuzz-subset-sys compiles HarfBuzz from `../../src`; give it
    # the source tree that cargo vendor does not copy.
    cp -R ${harfbuzzSrc}/src "$cargoDepsCopy/src"

    # No upstream opt-out yet: https://github.com/storytold/craft-libs/issues/492
    substituteInPlace apps/wordcraft/src/main.rs \
      --replace-fail 'app.set_startup_update_check(true);' 'app.set_startup_update_check(false);'
  '';

  cargoBuildFlags = [
    "--package=wordcraft"
    "--package=wordcraft-cli"
  ];

  cargoTestFlags = [
    "--package=wordcraft-cli"
  ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # tests are broken in Darwin (see https://github.com/storytold/wordcraft/issues/6630#issuecomment-6888749626)
    "--skip=strict::a_character_in_a_metafile_pictures_text_fails_strict_like_the_pages_own"
    "--skip=strict::an_uncovered_code_point_fails_strict_with_a_report_and_no_file"
    "--skip=strict::render_strict_refuses_an_uncovered_character_on_the_page_with_no_stdout_or_file"
  ];

  # The wordcraft-zotero tests talk to a fake Zotero over a loopback TCP socket.
  __darwinAllowLocalNetworking = true;

  nativeBuildInputs = [
    pkg-config
    patchelf
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xcbuild
    rcodesign
  ];

  buildInputs = [ aws-lc ];

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
        mkdir -p $out/share/icons
        cp -R assets/app-icon/hicolor $out/share/icons/
      install -Dm644 packaging/linux/ai.storyteller.wordcraft.desktop \
        $out/share/applications/ai.storyteller.wordcraft.desktop
      install -Dm644 packaging/linux/ai.storyteller.wordcraft.mime.xml \
        $out/share/mime/packages/ai.storyteller.wordcraft.xml
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      APP="$out/Applications/WordCraft.app"

      mkdir -p $APP/Contents/{MacOS,Resources}

      ln -s $out/bin/wordcraft $APP/Contents/MacOS/WordCraft

      cp $NIX_BUILD_TOP/source/assets/app-icon/wordcraft.icns $APP/Contents/Resources/WordCraft.icns

      sed -e "s/@VERSION@/${finalAttrs.version}/g" -e "s/@SHORT_VERSION@/${finalAttrs.version}/g" \
        -e "s/@BUILD_SHA@/unknown}/g" \
        "$NIX_BUILD_TOP/source/packaging/macos/Info.plist.in" >"$APP/Contents/Info.plist"
      plutil -lint "$APP/Contents/Info.plist"

      printf 'APPL????' >"$APP/Contents/PkgInfo"
      rcodesign sign \
        --code-signature-flags runtime \
        --entitlements-xml-file "$NIX_BUILD_TOP/source/packaging/macos/entitlements.plist" \
        "$APP/Contents/MacOS/WordCraft"
      rcodesign sign \
        --code-signature-flags runtime \
        --entitlements-xml-file "$NIX_BUILD_TOP/source/packaging/macos/entitlements.plist" \
        "$APP"
    '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath ${lib.makeLibraryPath runtimeDeps} $out/bin/wordcraft
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Word processor with DOCX, ODT and RTF support";
    homepage = "https://github.com/storytold/wordcraft";
    changelog = "https://github.com/storytold/wordcraft/releases/tag/${finalAttrs.src.tag}";
    # Bundled fonts and hyphenation data: see ATTRIBUTION.md in upstream.
    license =
      with lib.licenses;
      AND [
        (OR [
          mit
          asl20
        ])
        ofl
        cc0
        publicDomain
      ];
    maintainers = with lib.maintainers; [ sophronesis ];
    mainProgram = "wordcraft";
    platforms = rustc.meta.platforms;
  };
})
