{
  asciidoctor,
  fetchFromRadicle,
  pkg-config,
  libgit2_2,
  zstd,
  git,
  installShellFiles,
  lib,
  makeWrapper,
  man-db,
  rustPlatform,
  stdenv,
  xdg-utils,
  versionCheckHook,
  nixosTests,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "radicle-httpd";
  version = "0.32.0";

  __structuredAttrs = true;

  env.RADICLE_HTTPD_VERSION = finalAttrs.version;

  src = fetchFromRadicle {
    seed = "seed.radicle.dev";
    repo = "z4V1sjrXqjvFdnCUbxPFqd5p4DtH5";
    tag = "releases/httpd/${finalAttrs.version}";
    nonConeMode = true;
    sparseCheckout = [
      "/explorer/crates"
      "/explorer/Cargo.toml"
      "/explorer/Cargo.lock"
    ];
    rootDir = "explorer";
    hash = "sha256-Z/U7W6cpjjR/ajlGrUaf0zraO2Ed78o11A8M5uC0LoM=";
  };

  cargoHash = "sha256-3qwEvMM6afREqZTe4/YISTIw0V9zpnp7GYiU4Mzacco=";

  nativeBuildInputs = [
    asciidoctor
    installShellFiles
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    libgit2_2
    zstd
  ];

  nativeCheckInputs = [ git ];

  doCheck = stdenv.hostPlatform.isLinux;

  checkFlags = [ "--skip=children::tests::test_child_in_own_process_group" ];

  postInstall = ''
    for page in $(find -name '*.adoc'); do
      asciidoctor -d manpage -b manpage $page
      installManPage ''${page::-5}
    done
  '';

  postFixup = ''
    for program in $out/bin/* ;
    do
      wrapProgram "$program" \
        --prefix PATH : "${
          lib.makeBinPath [
            git
            man-db
            xdg-utils
          ]
        }"
    done
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  passthru = {
    tests = { inherit (nixosTests) radicle; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Radicle JSON HTTP API Daemon";
    longDescription = ''
      A Radicle HTTP daemon exposing a JSON HTTP API that allows someone to browse local
      repositories on a Radicle node via their web browser.
    '';
    homepage = "https://radicle.dev";
    changelog = "https://radicle.network/nodes/seed.radicle.dev/rad:z4V1sjrXqjvFdnCUbxPFqd5p4DtH5/tree/explorer/CHANGELOG.md";
    # cargo.toml says MIT and asl20, LICENSE file says GPL3
    license = with lib.licenses; [
      gpl3Only
      mit
      asl20
    ];
    platforms = lib.platforms.unix;
    teams = [ lib.teams.radicle ];
    maintainers = with lib.maintainers; [ gador ];
    mainProgram = "radicle-httpd";
  };
})
