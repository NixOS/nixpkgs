{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
}:

stdenv.mkDerivation rec {
  pname = "pass-update";
  version = "2.2.1";

  src = fetchFromGitHub {
    owner = "roddhjav";
    repo = "pass-update";
    rev = "v${version}";
    sha256 = "sha256-NFdPnGMs8myiHufeHAQUNDUuvDzYeoWYZllI9+4HL+s=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    bashNonInteractive # Shebang of lib/password-store/extensions/update.bash
  ];

  postPatch = ''
    substituteInPlace Makefile \
      --replace "BASHCOMPDIR ?= /etc/bash_completion.d" "BASHCOMPDIR ?= $out/share/bash-completion/completions"
  '';

  dontBuild = true;

  installFlags = [ "PREFIX=$(out)" ];

  meta = {
    description = "Pass extension that provides an easy flow for updating passwords";
    homepage = "https://github.com/roddhjav/pass-update";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      fpletz
      tadfisher
    ];
    platforms = lib.platforms.unix;
  };
}
