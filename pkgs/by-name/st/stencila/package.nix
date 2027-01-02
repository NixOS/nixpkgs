{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  buildNpmPackage,
  nodejs_26,
  versionCheckHook,
  nix-update-script,
  runCommand,

  # build-time
  cmake,
  mold,
  pkg-config,
  rustfmt,

  # run-time
  dbus,
  oniguruma,
  openssl,
  sqlite,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "stencila";
  version = "2.19.0";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "stencila";
    repo = "stencila";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/q9bwnMIuaPZJNSGHnFEsIJ+SPn25Y3GH/E2bVZNfxw=";
  };

  cargoHash = "sha256-gL5JwcUWRqtxCHlk+vocq39qdb6QKUFS8DfylJ8tqDo=";
  cargoBuildFlags = [
    "--package=stencila-cli"
    "--bin=stencila"
  ];

  # Upstream enables thin LTO, whose phase is silent and may exceed build
  # timeouts. Disabling it showed no measurable runtime difference.
  env.CARGO_PROFILE_RELEASE_LTO = "false";

  nativeBuildInputs = [
    cmake
    pkg-config
    rustfmt # required by headless_chrome's build script
    rustPlatform.bindgenHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ mold ];

  buildInputs = [
    dbus
    oniguruma
    openssl
    sqlite
    zstd
  ];

  preBuild = ''
    mkdir -p web
    ln -s ${finalAttrs.passthru.webDist} web/dist
  '';

  # requires language kernels, uv and network access
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [ "--subpackage=webDist" ];
    };

    webDist = buildNpmPackage {
      pname = "stencila-web-dist";

      inherit (finalAttrs)
        version
        src
        ;

      nodejs = nodejs_26;

      npmDepsFetcherVersion = 2;
      npmDepsHash = "sha256-YQEoEvtHw9WfD5WnNAH0YEBSmuCelvK3yqxR2ExhWUE=";

      dontNpmBuild = true;
      dontNpmInstall = true;

      buildPhase = ''
        runHook preBuild
        npm run build --workspace=@stencila/types
        npm run build --workspace=@stencila/web
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        cp -r web/dist $out
        runHook postInstall
      '';
    };

    tests.basic =
      runCommand "${finalAttrs.pname}-test"
        {
          nativeBuildInputs = [ finalAttrs.finalPackage ];
        }
        ''
          cat > demo.smd <<'EOF'
          # Smoke test

          ```js exec
          const x = 6 * 7;
          x
          ```

          Result: `x`{js exec}.
          EOF

          stencila render demo.smd out.html --yes
          grep -q 'stencila-integer>42</stencila-integer>' out.html
          touch $out
        '';
  };

  meta = {
    description = "CLI tool to create and publish data-driven documents";
    homepage = "https://stencila.io";
    changelog = "https://github.com/stencila/stencila/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    mainProgram = "stencila";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
    license = # see upstream's REUSE.toml for detailed info
      with lib.licenses;
      (AND [
        asl20
        mit # icons and themes
      ]);
  };
})
