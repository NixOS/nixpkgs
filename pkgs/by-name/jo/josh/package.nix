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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "26.08.28";
=======
<<<<<<< HEAD
  version = "26.08.28";
=======
  version = "26.12.04";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "26.12.04";
=======
  version = "26.08.28";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
in

rustPlatform.buildRustPackage {
  pname = "josh";
  inherit version;

  src = fetchFromGitHub {
    owner = "josh-project";
    repo = "josh";
    rev = "r${version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-9n4SO275NK3ioQVOW+mhTLr9UXnjsmqxjYV2trmlOp4=";
  };

  cargoHash = "sha256-rUL7GJmHTmOGAybSSoWFPeulDds/9GgYoEDg3nJ5O48=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-SWIR6HYU7dU0eEYJXfcUo+x1bMHX6Ub8rhI2hE1kC9Q=";
  };

  cargoHash = "sha256-hA25aFoE5905uS8gJctvK8gickXxrw/VoQNTSGwOpbQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-9n4SO275NK3ioQVOW+mhTLr9UXnjsmqxjYV2trmlOp4=";
  };

  cargoHash = "sha256-rUL7GJmHTmOGAybSSoWFPeulDds/9GgYoEDg3nJ5O48=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    libgit2
    openssl
    aws-lc
  ];

  nativeCheckInputs = [
    cacert
    git
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  __darwinAllowLocalNetworking = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  __darwinAllowLocalNetworking = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
