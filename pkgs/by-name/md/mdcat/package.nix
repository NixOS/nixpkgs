{
  lib,
  curl,
  oniguruma,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  asciidoctor,
  openssl,
  installShellFiles,
  makeWrapper,
  fzf,
  less,
  nix-update-script,
}:

rustPlatform.buildRustPackage rec {
  pname = "mdcat";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.20.2";
=======
<<<<<<< HEAD
  version = "2.20.2";
=======
  version = "2.21.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.21.0";
=======
  version = "2.20.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "BIRSAx2";
    repo = "mdcat";
    tag = "mdcat-${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-AVwPQeC2RYzLEf26xlr1RoNN72/JGIx/9zFaozd8+qs=";
=======
<<<<<<< HEAD
    hash = "sha256-AVwPQeC2RYzLEf26xlr1RoNN72/JGIx/9zFaozd8+qs=";
=======
    hash = "sha256-9jPGv4/w2YXLSoZUUejKw03vGTTzo/qi0VRJ6NvlimM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-9jPGv4/w2YXLSoZUUejKw03vGTTzo/qi0VRJ6NvlimM=";
=======
    hash = "sha256-AVwPQeC2RYzLEf26xlr1RoNN72/JGIx/9zFaozd8+qs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    pkg-config
    asciidoctor
    installShellFiles
    makeWrapper
  ];
  buildInputs = [
    curl
    oniguruma
    openssl
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-03V+KoN0kCsB3PyvsSxZwNWT8r+7ncFiNnhJ0H/R2tE=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-03V+KoN0kCsB3PyvsSxZwNWT8r+7ncFiNnhJ0H/R2tE=";
=======
  cargoHash = "sha256-q1ih0whasLt8ySaAbHpc0NQeLWJI6Z0I1Ojh9jrOi8w=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-q1ih0whasLt8ySaAbHpc0NQeLWJI6Z0I1Ojh9jrOi8w=";
=======
  cargoHash = "sha256-03V+KoN0kCsB3PyvsSxZwNWT8r+7ncFiNnhJ0H/R2tE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeCheckInputs = [
    # mdpick test pipes through `less -r`
    # Upstream fix: https://github.com/BIRSAx2/mdcat/pull/54
    # Can be removed when upstream is merged and released
    less
  ];

  postInstall = ''
    asciidoctor -b manpage -a reproducible -o mdcat.1 mdcat.1.adoc
    installManPage mdcat.1
    ln -s mdcat.1 $out/share/man/man1/mdless.1
    ln -s mdcat.1 $out/share/man/man1/mdpick.1
    ln -sr $out/bin/{mdcat,mdless}
    ln -sr $out/bin/{mdcat,mdpick}
    wrapProgram $out/bin/mdpick --suffix PATH : ${lib.makeBinPath [ fzf ]}
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    for bin in mdcat mdless mdpick; do
      installShellCompletion --cmd $bin \
        --bash <($out/bin/$bin --completions bash) \
        --fish <($out/bin/$bin --completions fish) \
        --zsh <($out/bin/$bin --completions zsh)
    done
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "mdcat-(.*)"
    ];
  };

  meta = {
    description = "cat for markdown";
    homepage = "https://github.com/BIRSAx2/mdcat";
    changelog = "https://github.com/BIRSAx2/mdcat/releases/tag/mdcat-${version}";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      SuperSandro2000
      giomf
    ];
  };
}
