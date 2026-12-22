{
  lib,
  ocamlPackages,
  stdenv,
  fetchFromGitHub,
  python3,
  dune,
  makeWrapper,
  pandoc,
  poppler-utils,
  testers,
  docfd,
}:

ocamlPackages.buildDunePackage rec {
  pname = "docfd";
  version = "13.3.0";

  minimalOCamlVersion = "5.2";

  src = fetchFromGitHub {
    owner = "darrenldl";
    repo = "docfd";
    tag = version;
    hash = "sha256-ZYfGMC5k2sdzR7u2BFR/az5yu345rzv1IBGjcze77oo=";
  };

  nativeBuildInputs = [
    python3
    dune
    makeWrapper
  ];

  buildInputs = with ocamlPackages; [
    angstrom
    cmdliner
    containers-data
    decompress
    diet
    digestif
    eio_main
    fmt
    lwd
    nottui
    nottui-unix
    notty-community
    sqlite3
    ocolor
    oseq
    ppx_deriving
    ppxlib
    progress
    re
    spelll
    timedesc
    uucp
    uuseg
    yojson
  ];

  postInstall = ''
    wrapProgram $out/bin/docfd --prefix PATH : "${
      lib.makeBinPath [
        pandoc
        poppler-utils
      ]
    }"
  '';

  passthru.tests.version = testers.testVersion { package = docfd; };

  meta = {
    description = "TUI multiline fuzzy document finder";
    longDescription = ''
      Think interactive grep for text and other document files.
      Word/token based instead of regex and line based, so you
      can search across lines easily. Aims to provide good UX via
      integration with common text editors and other file viewers.
    '';
    homepage = "https://github.com/darrenldl/docfd";
    changelog = "https://github.com/darrenldl/docfd/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kamadorueda ];
    platforms = lib.platforms.all;
    mainProgram = "docfd";
  };
}
