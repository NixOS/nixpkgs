{
  lib,
  stdenv,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  pkg-config,
  bashNonInteractive,
  file,
  ncurses,
  readline,
  which,
  musl-fts,
  pcre2,
  gnused,
  # options
  conf ? null,
  withIcons ? false,
  withNerdIcons ? false,
  withEmojis ? false,
  withPcre ? false,
  extraMakeFlags ? [ ],
}:

# Mutually exclusive options
assert withIcons -> (!withNerdIcons && !withEmojis);
assert withNerdIcons -> (!withIcons && !withEmojis);
assert withEmojis -> (!withIcons && !withNerdIcons);

stdenv.mkDerivation (finalAttrs: {
  pname = "nnn";
  version = "5.3";

  src = fetchFromGitHub {
    owner = "jarun";
    repo = "nnn";
    tag = "v${finalAttrs.version}";
    hash = "sha256-l6/q3eFX/M4hvxOuKm31Xh+UBV+McvH09Sa7yK2/+W4=";
  };

  patches = [
    # Nix-specific: ensure nnn passes correct arguments to the Nix file command on Darwin.
    # By default, nnn expects the macOS default file command, not the one provided by Nix.
    # However, both commands use different arguments to obtain the MIME type.
    ./darwin-fix-file-mime-opts.patch
  ];

  configFile = lib.optionalString (conf != null) (builtins.toFile "nnn.h" conf);
  preBuild = lib.optionalString (conf != null) "cp ${finalAttrs.configFile} src/nnn.h";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
    pkg-config
  ];
  buildInputs = [
    bashNonInteractive # Shebangs of the plugins
    readline
    ncurses
  ]
  ++ lib.optional stdenv.hostPlatform.isMusl musl-fts
  ++ lib.optional withPcre pcre2;

  env = lib.optionalAttrs stdenv.hostPlatform.isMusl {
    NIX_CFLAGS_COMPILE = "-I${musl-fts}/include";
    NIX_LDFLAGS = "-lfts";
  };

  makeFlags = [
    "PREFIX=$(out)"
  ]
  ++ lib.optionals withIcons [ "O_ICONS=1" ]
  ++ lib.optionals withNerdIcons [ "O_NERD=1" ]
  ++ lib.optionals withEmojis [ "O_EMOJI=1" ]
  ++ lib.optionals withPcre [ "O_PCRE2=1" ]
  ++ extraMakeFlags;

  binPath = lib.makeBinPath [
    file
    which
    gnused
  ];

  installTargets = [
    "install"
    "install-desktop"
  ];

  postInstall = ''
    installShellCompletion --bash --name nnn.bash misc/auto-completion/bash/nnn-completion.bash
    installShellCompletion --fish misc/auto-completion/fish/nnn.fish
    installShellCompletion --zsh misc/auto-completion/zsh/_nnn

    cp -r plugins $out/share
    cp -r misc/quitcd $out/share/quitcd

    wrapProgram $out/bin/nnn --prefix PATH : "$binPath"
  '';

  meta = {
    description = "Small ncurses-based file browser forked from noice";
    homepage = "https://github.com/jarun/nnn";
    changelog = "https://github.com/jarun/nnn/blob/v${finalAttrs.version}/CHANGELOG";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ sikmir ];
    mainProgram = "nnn";
  };
})
