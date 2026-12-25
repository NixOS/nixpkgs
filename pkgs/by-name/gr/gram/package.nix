{
  lib,
  rustPlatform,
  fetchFromCodeberg,
  cmake,
  pkg-config,
  protobuf,
  fontconfig,
  openssl,
  sqlite,
  zlib,
  zstd,
  libxkbcommon,
  wayland,
  libxcb,
  stdenv,
  libGL,
  vulkan-loader,
  envsubst,
  nix-update-script,
  versionCheckHook,
  cargo-bundle,
  git,
  testers,
  writableTmpDirAsHomeHook,

  buildRemoteServer ? true,
  buildExtensionCli ? true,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gram";
  version = "3.8.1";

  outputs = [
    "out"
  ]
  ++ lib.optionals buildRemoteServer [
    "remote_server"
  ]
  ++ lib.optionals buildExtensionCli [
    "extension_cli"
  ];

  src = fetchFromCodeberg {
    owner = "GramEditor";
    repo = "gram";
    tag = finalAttrs.version;
    hash = "sha256-Tl8W6MCC6rew9nGRvifBDkgLec5DgwhgCdsD69SGizM=";
  };

  cargoLock.lockFile = ./Cargo.lock;
  cargoLock.outputHashes = {
    "async-pipe-0.1.3" = "sha256-g120X88HGT8P6GNCrzpS5SutALx5H+45Sf4iSSxzctE=";
    "async-task-4.7.1" = "sha256-Hwf3AHNZO7Dg04nUymF+Sc9SxkO0HY8hTFRMK7dSsTM=";
    "calloop-0.14.3" = "sha256-5lWGGm6Wehf3RNFnhll0hMlUCXeVFHeoyHN4pbMS9zQ=";
    "cosmic-text-0.19.0" = "sha256-1CA6i1HCk403aDe8afNa0mbp21a4SVkj8RdeOlXAIvY=";
    "dap-types-0.0.1" = "sha256-H8QwXMcq5CH8qjzNw1eXQhNhPet+662kmn5LomIBzGo=";
    "lsp-types-0.95.1" = "sha256-pYWWVOhY6yO2OSwwgSU9JHs7ofYwGev9GmFlhDZdkbw=";
    "notify-9.0.0-rc.6" = "sha256-02MJHdfR6S6AZsGZR67MS2kGhtsmmQdtRwbUcgnud8Y=";
    "pet-0.1.0" = "sha256-sLhWf3/HG082di0+leToXTfcEtpy+rM6Mtr7JdYNyeg=";
    "rav1d-1.1.1" = "sha256-r9gBB4dhmjI/psHLMyEuk6Ye16IOdH5BJg0k9OrMkdI=";
    "tree-sitter-cpp-0.23.4" = "sha256-x3gDJ7/lukdOwfRFKrHZqV2zZ3Buqel5GcfbFnxStLU=";
    "tree-sitter-erlang-0.21.0" = "sha256-K4ytlHKE5YW8gu1YvXVv9bKrpU6o0I7NNP0kXcV4mSk=";
    "tree-sitter-git-rebase-0.1.0" = "sha256-EV/Ecfzu3jZ5BQynRxn8NJ+lfi9i5ixs+u1e72uZBJA=";
    "tree-sitter-gitcommit-0.0.1" = "sha256-Z1BDWFXve4lRa6cTQyVHAfVo2ZFhcxKdRYpyWqbU4lY=";
    "tree-sitter-gleam-1.0.0" = "sha256-On7dNd5YpUvIZ+2BatLjdzurAavFSw+SxRjSf0Sr0Xw=";
    "tree-sitter-gomod-1.1.1" = "sha256-OfhV3lxdyIhA3XZYbafEtdOsQsTCSSCBrN3WbzSVg0g=";
    "tree-sitter-gowork-0.0.1" = "sha256-WRMgGjOlJ+bT/YnSBeSLRTLlltA5WwTvV0Ow/949+BE=";
    "tree-sitter-heex-0.9.0" = "sha256-1p2drpkA+5o+WSH5cv+zPVx30lNhQ9bqX5JHA0YSS2Y=";
    "tree-sitter-lua-0.5.0" = "sha256-VzaaN5pj7jMAb/u1fyyH6XmLI+yJpsTlkwpLReTlFNY=";
    "tree-sitter-md-0.5.3" = "sha256-WUVN7+lzDI+VC5PuJjhHiS4JpVr1x0Ic30i2tVrI6W8=";
    "tree-sitter-nix-0.3.0" = "sha256-cSiBd0XkSR8l1CF2vkThWUtMxqATwuxCNO5oy2kyOZY=";
    "tree-sitter-odin-1.3.0" = "sha256-aPeaGERAP1Fav2QAjZy1zXciCuUTQYrsqXaSQsYG0oU=";
    "tree-sitter-roto-0.1.0" = "sha256-gZRvPCUcNOP4TCMOKdiKkfSHbyzo2FrQ5WOGGehyqc4=";
    "tree-sitter-scheme-0.24.7-1" = "sha256-aFonUd15PJkQmz5lDJthtd1rU+8OXNknHDlgqH2s+OA=";
    "tree-sitter-sequel-0.3.11" = "sha256-VP9W8X+S51oEAc2MMl5ALf7aglYZ2Ai38MGSo/FOL98=";
    "tree-sitter-typescript-0.23.2" = "sha256-Hjtr5QpetJrrs1EL2QH24uc1erJLUHQGQfDUbjkmF9M=";
    "tree-sitter-yaml-0.6.1" = "sha256-95u/bq74SiUHW8lVp3RpanmYS/lyVPW0Inn8gR7N3IQ=";
    "tree-sitter-zig-1.1.2" = "sha256-T9Q6EhJ20tH5v1fUlnNA3UcdX52DMZE/PQjPWQtcHw0=";
    "xim-ctext-0.3.0" = "sha256-pRT4Sz1JU9ros47/7pmIW9kosWOGMOItcnNd+VrvnpE=";
    "zed-reqwest-0.12.15-zed" = "sha256-mO7cT3c5a3s3D3yv8B7E961ffuqHxnhn9+Y+CGk9Rxo=";
  };

  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    protobuf
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    cargo-bundle
    rustPlatform.bindgenHook
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [
    openssl
    sqlite
    zlib
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    fontconfig
    libxcb
    libxkbcommon
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    git
  ];

  cargoBuildFlags = [
    "--package=gram"
    "--package=cli"
  ]
  ++ lib.optionals buildRemoteServer [ "--package=remote_server" ]
  ++ lib.optionals buildExtensionCli [ "--package=extension_cli" ];

  env = {
    # Installed binaries are stripped during fixup, so delete.
    CARGO_PROFILE_RELEASE_DEBUG = "false";

    ALLOW_MISSING_LICENSES = true;
    OPENSSL_NO_VENDOR = true;
    LIBSQLITE3_SYS_USE_PKG_CONFIG = true;
    ZSTD_SYS_USE_PKG_CONFIG = true;
    RELEASE_VERSION = finalAttrs.version;
    GRAM_UPDATE_EXPLANATION = "Updates are handled by nixpkgs";
  };

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  useNextest = true;

  remoteServerExecutableName = "gram-remote-server-stable-${finalAttrs.version}";
  installPhase = ''
    runHook preInstall

    release_target="target/${stdenv.hostPlatform.rust.cargoShortTarget}/release"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # cargo-bundle expects the binary in target/release
    mv $release_target/gram target/release/gram

    pushd crates/gram
    # Select the stable bundle and migrate its macOS keys to cargo-bundle 0.12's schema.
    substituteInPlace Cargo.toml \
          --replace-fail '[package.metadata.bundle-stable]' '[package.metadata.bundle]' \
          --replace-fail 'osx_minimum_system_version' 'osx.minimum_system_version' \
          --replace-fail 'osx_info_plist_exts' 'osx.info_plist_exts' \
          --replace-fail 'osx_url_schemes' 'osx.url_schemes'
    export CARGO_BUNDLE_SKIP_BUILD=true
    app_path=$(cargo bundle --release --format osx | xargs)
    popd

    mkdir -p $out/Applications $out/bin
    # Gram expects git next to its own binary
    ln -s ${lib.getExe git} $app_path/Contents/MacOS/git
    mv $release_target/cli $app_path/Contents/MacOS/cli
    mv $app_path $out/Applications/

    # Physical location of the CLI must be inside the app bundle as this is used
    # to determine which app to start
    ln -s $out/Applications/Gram.app/Contents/MacOS/cli $out/bin/gram
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm755 $release_target/gram $out/libexec/gram-editor
    install -Dm755 $release_target/cli $out/bin/gram

    install -Dm644 $src/crates/gram/resources/app.liten.Gram.svg $out/share/icons/hicolor/scalable/apps/app.liten.Gram.svg
    install -Dm644 $src/crates/gram/resources/app.liten.Gram-symbolic.svg $out/share/icons/hicolor/scalable/apps/app.liten.Gram-symbolic.svg

    # See https://codeberg.org/GramEditor/gram/src/branch/main/crates/gram/resources/gram.desktop.in
    (
      export DO_STARTUP_NOTIFY="true"
      export APP_CLI="gram"
      export APP_ICON="app.liten.Gram"
      export APP_NAME="Gram"
      export APP_ARGS="%U"
      mkdir -p "$out/share/applications"
      ${lib.getExe envsubst} < "crates/gram/resources/gram.desktop.in" > "$out/share/applications/app.liten.Gram.desktop"
    )
  ''
  + lib.optionalString buildRemoteServer ''
    install -Dm755 $release_target/remote_server $remote_server/bin/${finalAttrs.remoteServerExecutableName}
  ''
  + lib.optionalString buildExtensionCli ''
    install -Dm755 $release_target/gram-extension $extension_cli/bin/gram-extension
  ''
  + ''
    runHook postInstall
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf $out/libexec/gram-editor --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    }
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      remoteServerVersion = testers.testVersion {
        package = finalAttrs.finalPackage.remote_server;
        command = "${finalAttrs.remoteServerExecutableName} version";
      };
    };
  };

  meta = {
    description = "Powerful and modern source code editor";
    homepage = "https://gram-editor.com";
    changelog = "https://codeberg.org/GramEditor/gram/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      niklaskorz
      backspace-phill
    ];
    mainProgram = "gram";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
