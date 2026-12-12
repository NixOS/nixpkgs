{
  lib,
  stdenv,
  fetchFromGitHub,
  docutils,
  makeWrapper,
  bashNonInteractive,
  gnupg,
  curl,
  rsync,
  coreutils,
  gawk,
  gnused,
  gnugrep,
}:

stdenv.mkDerivation rec {
  pname = "git-remote-gcrypt";
  version = "1.5";
  rev = version;

  src = fetchFromGitHub {
    inherit rev;
    owner = "spwhitton";
    repo = "git-remote-gcrypt";
    sha256 = "sha256-uy6s3YQwY/aZmQoW/qe1YrSlfNHyDTXBFxB6fPGiPNQ=";
  };

  outputs = [
    "out"
    "man"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    docutils
    makeWrapper
  ];

  # Shebang of git-remote-gcrypt
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    prefix="$out" ./install.sh
    wrapProgram "$out/bin/git-remote-gcrypt" \
      --prefix PATH ":" "${
        lib.makeBinPath [
          gnupg
          curl
          rsync
          coreutils
          gawk
          gnused
          gnugrep
        ]
      }"
  '';

  meta = {
    homepage = "https://spwhitton.name/tech/code/git-remote-gcrypt";
    description = "Git remote helper for GPG-encrypted remotes";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ montag451 ];
    platforms = lib.platforms.unix;
    mainProgram = "git-remote-gcrypt";
  };
}
