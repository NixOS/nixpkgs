{
  lib,
  fetchFromGitHub,
  rustPlatform,
  libgit2,
  openssl,
  pkg-config,
  makeWrapper,
  git,
  aws-lc,
  cacert,
}:

let
  version = "26.12.04";
in

rustPlatform.buildRustPackage {
  pname = "josh";
  inherit version;

  src = fetchFromGitHub {
    owner = "josh-project";
    repo = "josh";
    rev = "r${version}";
    hash = "sha256-SWIR6HYU7dU0eEYJXfcUo+x1bMHX6Ub8rhI2hE1kC9Q=";
  };

  cargoHash = "sha256-hA25aFoE5905uS8gJctvK8gickXxrw/VoQNTSGwOpbQ=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    libgit2
    openssl
    aws-lc
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    cacert
    git
  ];

  __darwinAllowLocalNetworking = true;

  cargoBuildFlags = [ "--workspace" ];
  # hyperlink_is_plain_text_when_not_a_tty assumes stderr is not a tty, which
  # does not hold during a nix build (the builder's stderr is a tty).
  cargoTestFlags = [
    "--workspace"
    "--"
    "--skip"
    "hyperlink_is_plain_text_when_not_a_tty"
  ];

  # used to teach josh itself about its version number
  env.JOSH_VERSION = "r${version}";

  # josh and josh-filter are used interactively, so git is likely already in PATH
  postInstall = ''
    wrapProgram "$out/bin/josh-proxy" --prefix PATH : "${git}/bin"
  '';

  meta = {
    description = "Just One Single History";
    homepage = "https://josh-project.github.io/josh/";
    downloadPage = "https://github.com/josh-project/josh";
    changelog = "https://github.com/josh-project/josh/releases/tag/r${version}";
    license = lib.licenses.mit;
    maintainers = [
      lib.maintainers.sternenseemann
      lib.maintainers.tazjin
    ];
    platforms = lib.platforms.all;
  };
}
