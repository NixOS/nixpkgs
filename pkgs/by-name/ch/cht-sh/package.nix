{
  lib,
  stdenv,
  fetchFromGitHub,
  unstableGitUpdater,
  bashNonInteractive,
  makeWrapper,
  curl,
  ncurses,
  rlwrap,
  xsel,
}:

stdenv.mkDerivation {
  pname = "cht.sh";
  version = "0-unstable-2026-09-22";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [
    bashNonInteractive # Shebang of cht.sh
  ];

  src = fetchFromGitHub {
    owner = "chubin";
    repo = "cheat.sh";
    rev = "06af0000259bde1a347da368225c5962d7ffed3e";
    sha256 = "v9NpTSBMAYIt14jSAQJQAUsBUvVjRQDo6VUc2p1lwBE=";
  };

  # Fix ".cht.sh-wrapped" in the help message
  postPatch = "substituteInPlace share/cht.sh.txt --replace '\${0##*/}' cht.sh";

  installPhase = ''
    install -m755 -D share/cht.sh.txt "$out/bin/cht.sh"

    # install shell completion files
    mkdir -p $out/share/bash-completion/completions $out/share/zsh/site-functions $out/share/fish/{vendor_completions.d,vendor_functions.d}
    mv share/bash_completion.txt $out/share/bash-completion/completions/cht.sh
    cp share/zsh.txt $out/share/zsh/site-functions/_cht
    cp share/fish.txt $out/share/fish/vendor_functions.d/cht.sh.fish

    # Create a fish completion file for cht.sh that wraps cheat.sh completion
    echo "complete -c cht.sh -w cheat.sh" > $out/share/fish/vendor_completions.d/cht.sh.fish

    wrapProgram "$out/bin/cht.sh" \
      --prefix PATH : "${
        lib.makeBinPath [
          curl
          rlwrap
          ncurses
          xsel
        ]
      }"
  '';

  passthru.updateScript = unstableGitUpdater {
    url = "https://github.com/chubin/cheat.sh.git";
  };

  meta = {
    description = "CLI client for cheat.sh, a community driven cheat sheet";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      fgaz
      evanjs
    ];
    homepage = "https://github.com/chubin/cheat.sh";
    mainProgram = "cht.sh";
  };
}
