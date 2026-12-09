{
  lib,
  stdenv,
  fetchFromGitHub,
  perl,
}:

stdenv.mkDerivation rec {
  pname = "urxvt-tabbedex";
  version = "26.50";

  src = fetchFromGitHub {
    owner = "mina86";
    repo = "urxvt-tabbedex";
    rev = "v${version}";
    hash = "sha256-MWrJceMJ65Q/GR1JEgt/mMlpTTtZD0gYhbMZjEdpymc=";
  };

  nativeBuildInputs = [ perl ];

  installFlags = [ "PREFIX=$(out)" ];

  meta = {
    description = "Tabbed plugin for rxvt-unicode with many enhancements";
    homepage = "https://github.com/mina86/urxvt-tabbedex";
    maintainers = [ ];
    platforms = with lib.platforms; unix;
    license = lib.licenses.gpl3Plus;
  };
}
