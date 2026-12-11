{
  lib,
  stdenv,
  rustPlatform,
  versionCheckHook,
  fetchFromGitHub,
  pkg-config,
  cmake,
  vulkan-loader,
  libxkbcommon,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  wayland,
  dbus,
  craft-fonts,

  nix-update-script,
}:

let
  runtimeDeps = [
    libxkbcommon
    libx11
    libxcb
    libxcursor
    libxi
    wayland
    vulkan-loader
    libxrandr
    dbus
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pdfcraft";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.23.1";
=======
<<<<<<< HEAD
  version = "0.23.1";
=======
  version = "0.23.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.23.2";
=======
  version = "0.23.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "pdfcraft";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-2Qkuzall+VKonPWw3joFYtlVq/eri5hFhgS+avOeoPc=";
  };

  cargoHash = "sha256-Lv0SSPqxq0lJE3zb0JCQKz1hSjnSThdxZnkqb54fO04=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-vtTyfe4I65pcPxSBg9jaXex8LF9s23sFitPBT3/GXOw=";
  };

  cargoHash = "sha256-XmJ1BXzxoIokmqZmYdVOMMfn2XkcVBwjH9N8ZlraGOs=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-2Qkuzall+VKonPWw3joFYtlVq/eri5hFhgS+avOeoPc=";
  };

  cargoHash = "sha256-Lv0SSPqxq0lJE3zb0JCQKz1hSjnSThdxZnkqb54fO04=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # [[patch.unused]] entries in Cargo.toml (egui forks, krilla) break cargo --offline in the sandbox.
  postPatch = ''
    sed -i -E '/^(egui_demo_lib|egui_inspection|egui_system_font_provider|krilla) = /d' Cargo.toml

    # No upstream opt-out yet: https://github.com/storytold/craft-libs/issues/492
    substituteInPlace apps/pdfcraft/src/main.rs \
      --replace-fail 'app.set_startup_update_check(!is_nightly());' 'app.set_startup_update_check(false);'
  ''
  + lib.optionalString stdenv.hostPlatform.isx86_64 ''
        # rten-gemm uses AVX512-VNNI intrinsics that fail to compile with nixpkgs rustc.
        substituteInPlace "$cargoDepsCopy"/source-registry-0/rten-gemm-*/src/i8dot.rs \
          --replace-fail \
          '            if let Some(isa) = x86_64::Avx512VnniIsa::new() {
                    return unsafe { dispatch_avx512_vnni(isa, self) };
                }
    ' \
          ""
  '';

  __structuredAttrs = true;

  env = {
    CRAFT_FONTS_DIR = craft-fonts;
    CRAFT_FONTS_REQUIRED = "1";
  };

  cargoBuildFlags = [
    "--package=pdfcraft"
    "--package=pdfcraft-cli"
  ];

  nativeBuildInputs = [
    pkg-config
    cmake
  ];

  # Use bundled AWS-LC: BORINGSSL_NO_STATIC_INITIALIZER lets the app handle
  # OPENSSL_ia32cap itself; the system library aborts before main.
  # https://github.com/storytold/pdfcraft/issues/2916
  preBuild = ''
    unset AWS_LC_SYS_USE_SYSTEM
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 packaging/linux/ai.storyteller.pdfcraft.desktop \
      $out/share/applications/ai.storyteller.pdfcraft.desktop
    mkdir -p $out/share/icons
    cp -R assets/app-icon/hicolor $out/share/icons/
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath ${lib.makeLibraryPath runtimeDeps} $out/bin/pdfcraft
  '';

  # The `pdfcraft` crate runs live GPU tests; software rendering in CI is too slow.
  cargoTestFlags = [
    "--package=pdfcraft-cli"
  ];

  # pdfcraft-cli `ui_control` tests bind loopback TCP (sandbox blocks without this on Darwin).
  __darwinAllowLocalNetworking = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source PDF workbench for reading, organizing, and securing documents";
    homepage = "https://github.com/storytold/pdfcraft";
    changelog = "https://github.com/storytold/pdfcraft/releases/tag/${finalAttrs.src.tag}";
    license =
      with lib.licenses;
      AND [
        (OR [
          mit
          asl20
        ])
        ofl
      ];
    maintainers = with lib.maintainers; [ cleboost ];
    mainProgram = "pdfcraft";
  };
})
