{
  lib,
  stdenv,
  fetchFromGitHub,
  git,
  perl,
  bashNonInteractive,
  gawk,
}:

stdenv.mkDerivation rec {
  pname = "topgit";
  version = "0.19.14";

  src = fetchFromGitHub {
    owner = "mackyle";
    repo = "topgit";
    rev = "${pname}-${version}";
    sha256 = "sha256-FMrkoJwgBkFvi3tewtqu+b9sRuNPCNCG6BrcnAbx0sk=";
  };

  makeFlags = [ "prefix=${placeholder "out"}" ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    perl
    git
  ];

  # Shebangs of tg, the tg-* commands and the awk scripts
  buildInputs = [
    bashNonInteractive
    gawk
  ];

  postInstall = ''
    install -Dm644 README -t "$out/share/doc/${pname}-${version}/"
    install -Dm755 contrib/tg-completion.bash -t "$out/share/bash-completion/completions/"
  '';

  meta = {
    description = "TopGit manages large amount of interdependent topic branches";
    mainProgram = "tg";
    homepage = "https://github.com/mackyle/topgit";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.unix;
    maintainers = [ ];
  };
}
