{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  pkg-config,
  aws-lc,
  cacert,
  libgit2,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;
  pname = "tola";
  version = "0.8.3";

  src = fetchFromGitHub {
    owner = "tola-rs";
    repo = "tola-ssg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qd0OlY7GK0aONzF7e+nVZBBw7u6W1z+g//VwsaJEMbw=";
  };

  nativeBuildInputs = [
    pkg-config
    cmake
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin rustPlatform.bindgenHook;

  buildInputs = [
    aws-lc
    libgit2
    sqlite
  ];

  cargoHash = "sha256-MNkfhiQf9Rt9kTkwxjmPCgnjMizuztn4Gf/Y6qQK9tE=";

  # Tests bind localhost TCP listeners on macOS.
  __darwinAllowLocalNetworking = true;

  # In the Darwin sandbox, FSEvents is not available.  Therefore, we only turn on tests that
  # require it if we are not on the Darwin platform.
  checkFeatures = lib.optional (!stdenv.hostPlatform.isDarwin) "fsevents-tests";

  # `reqwest` needs a CA bundle even for localhost tests.
  nativeCheckInputs = [
    cacert
  ];

  cargoTestFlags = [ "--workspace" ];

  meta = {
    description = "Typst-based static site generator";
    homepage = "https://tola.build";
    license = lib.licenses.mit;
    mainProgram = "tola";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      kawayww
      matthiasbeyer
      jthulhu
    ];
  };
})
