{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  autoPatchelfHook,
  makeBinaryWrapper,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  python3,
  ripgrep,
  fd,
  libxcb,
}:

buildNpmPackage (finalAttrs: {
  pname = "feynman";
  version = "0.5.92";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Companion-Inc";
    repo = "feynman";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KVuNEBCwkLXP3OKrIv26Nzz9hCE4KmXe+NNts+lZ53E=";
  };

  npmDepsHash = "sha256-9uLn/BP1S/pKRcG+3qJobYRkD5Saek9nka1Acg5dj9k=";
  npmDepsFetcherVersion = 2;

  nativeBuildInputs = [
    makeBinaryWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc.cc.lib
    libxcb
  ];

  # npm installs the musl build of liteparse alongside the glibc one; it can't load on Nix
  postInstall = ''
    rm -rf $out/lib/node_modules/@companion-ai/feynman/node_modules/@llamaindex/liteparse-linux-x64-musl
  '';

  postFixup = ''
    wrapProgram $out/bin/feynman \
      --prefix PATH : ${
        lib.makeBinPath [
          python3
          ripgrep
          fd
        ]
      } \
      --set-default PI_SKIP_VERSION_CHECK 1 \
      --set-default FEYNMAN_TELEMETRY off
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open source AI research agent";
    homepage = "https://feynman.is/";
    downloadPage = "https://www.npmjs.com/package/@companion-ai/feynman";
    changelog = "https://github.com/Companion-Inc/feynman/blob/${finalAttrs.src.rev}/RELEASES.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ZappD0S ];
    mainProgram = "feynman";
  };
})
