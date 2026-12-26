{
  lib,
  buildGoModule,
  coreutils,
  fetchurl,
  fcitx5,
  nix-update-script,
  pkg-config,
  python3,
  python3Packages,
}:

buildGoModule (finalAttrs: {
  pname = "fcitx5-0c";
  version = "0.9.8-1";

  # The compiled dictionaries are only shipped in the release tarball.
  src = fetchurl {
    url = "https://github.com/0c-biggo/0c-ime/releases/download/v${finalAttrs.version}/0c-ime-${finalAttrs.version}.tar.xz";
    hash = "sha256-ZaXdVjLW6bGMa0HBuVHCDYIu98pbRsc4dyMKvtXkR6Q=";
  };

  vendorHash = "sha256-5YgOPhb7izb9V+omeVimWZMn0XWX2DOkgrLrr6v/yKE=";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    python3
  ];

  buildInputs = [ fcitx5 ];

  nativeCheckInputs = [ python3Packages.numpy ];

  # These paths are compiled into the binaries, so build and install must agree.
  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "VERSION=${finalAttrs.version}"
    "IBUS=0" # only the Fcitx5 frontend is packaged
    "SETTINGS=0" # separate Tauri application
  ];

  buildPhase = ''
    runHook preBuild
    make build -j$NIX_BUILD_CORES "''${makeFlags[@]}"
    runHook postBuild
  '';

  preCheck = ''
    substituteInPlace internal/servercheck/main_test.go \
      --replace-fail /usr/bin/false ${lib.getExe' coreutils "false"}
    # Isolated mode ignores PYTHONPATH, which provides numpy.
    substituteInPlace platforms/neural/qsel/Makefile \
      --replace-fail '$(PY) -I' '$(PY)'
  '';

  checkPhase = ''
    runHook preCheck
    make test-native -j$NIX_BUILD_CORES
    make -C platforms/neural/qsel test
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    make install "''${makeFlags[@]}"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/libexec/0c/0c-server -check-data -data $out/share/0c/data
    runHook postInstallCheck
  '';

  # Tags such as zigen-v0.9.8 belong to another product in the same repository.
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v([0-9.-]+)$"
    ];
  };

  meta = {
    description = "Zhuyin input method for Fcitx5 with on-device Transformer reranking";
    homepage = "https://github.com/0c-biggo/0c-ime";
    changelog = "https://github.com/0c-biggo/0c-ime/blob/v${finalAttrs.version}/CHANGELOG.md";
    license =
      with lib.licenses;
      AND [
        agpl3Only
        asl20 # OpenCC conversion tables
        # dictionaries and icons
        cc-by-40
        cc-by-sa-40
        mit
      ];
    maintainers = with lib.maintainers; [ lemonilemon ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
