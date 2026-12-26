{
  lib,
  aws-lc,
  libgit2,
  oniguruma,
  sqlite,
  zlib,
  nix-update-script,
  openssl,
  makeWrapper,
  git,
  dbus,
  pkg-config,
  fetchFromGitHub,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;
  pname = "but";
  version = "0.23.7";
  src = fetchFromGitHub {
    owner = "gitbutlerapp";
    repo = "gitbutler";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-2q7OBZmk7/R+uZ96k6PYIn3F1SyzN61D7/6p+LjYFbA=";
  };

  cargoHash = "sha256-8IJvzWCqHdP1DFCs0Uo5sjSjHn8Nfhd2j91dxcrljNk=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];
  buildInputs = [
    aws-lc
    (libgit2.override { withExperimentalSha256 = true; })
    openssl
    dbus
    oniguruma
    sqlite
    zlib
  ];

  nativeCheckInputs = [ git ];

  postFixup = ''
    wrapProgram $out/bin/${finalAttrs.pname} \
      --prefix PATH : ${lib.makeBinPath [ git ]}
  '';

  env = {
    VERSION = finalAttrs.version;
  };

  postPatch = ''
    # gix-testtools execve's fixture scripts directly; their `#!/usr/bin/env bash`
    # shebang can't resolve in the nix sandbox (no /usr/bin), so point them at
    # the actual bash from the build environment.
    patchShebangs crates/but/tests/fixtures/scenario/*.sh
  '';

  cargoBuildFlags = [
    "-p"
    "but"
  ];
  buildFeatures = [ "packaged-but-distribution" ];

  cargoTestFlags = [
    "-p"
    "but"
  ];
  checkFlags = lib.map (t: "--skip=${t}") [
    # TUI SVG snapshots resolve the system file-opener (xdg-open → desktop
    # associations; e.g. Thunar on Xfce) instead of upstream's fixture opener.
    "command::legacy::status::tui::tests::open_tests::"
    # These tests rely on builtin programs that only exist in debug builds
    # (#[cfg(debug_assertions)] in but-api/src/open/program.rs), while nixpkgs
    # runs the test suite with --profile release (matching what ships).
    "command::open::"
    # Expects the skill stub to carry `version: dev`, which only unversioned
    # builds write; this package sets VERSION, so the stub carries the release.
    "command::skill::serve::skill_check_update_keeps_a_stale_stub_a_stub"
  ];
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "release/(.*)"
    ];
  };

  meta = {
    description = "GitButler CLI for virtual branches and stacked diffs";
    homepage = "https://gitbutler.com";
    changelog = "https://github.com/gitbutlerapp/gitbutler/releases/tag/release/${finalAttrs.version}";
    license = lib.licenses.fsl11Mit;
    mainProgram = "but";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ parry-97 ];
  };
})
