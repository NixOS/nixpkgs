{
  lib,
  fetchFromGitHub,
  bashNonInteractive,
  stdenvNoCC,
  w3m,
  curl,
  jq,
  makeWrapper,
  installShellFiles,
  xclip,
}:

stdenvNoCC.mkDerivation rec {
  pname = "tmpmail";
  version = "1.2.3";

  src = fetchFromGitHub {
    owner = "sdushantha";
    repo = "tmpmail";
    rev = "v${version}";
    sha256 = "sha256-s4c1M4YHK/CNpH7nPt7rRqlkLUZrpBXvAVS/qxCai9c=";
  };

  dontConfigure = true;

  dontBuild = true;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
  ];

  # Shebang of tmpmail
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    mkdir -p $out/bin
    install -Dm755 -t $out/bin tmpmail
    installManPage tmpmail.1
    wrapProgram $out/bin/tmpmail --prefix PATH : ${
      lib.makeBinPath [
        w3m
        curl
        jq
        xclip
      ]
    }
  '';

  meta = {
    homepage = "https://github.com/sdushantha/tmpmail";
    description = "Temporary email right from your terminal written in POSIX sh";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "tmpmail";
  };
}
