{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  makeWrapper,
  perl,
  bashNonInteractive,
  ffmpeg-full,
  gawk,
  imagemagick,
  xdpyinfo,
  xprop,
  xrectsel,
  xwininfo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ffcast";
  version = "2.5.1";

  src = fetchFromGitHub {
    owner = "ropery";
    repo = "FFcast";
    rev = finalAttrs.version;
    sha256 = "sha256-kxqwDGEguFTFHkQzXctXqxslt0+bYnfUdQ8C/8+eTXo=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    makeWrapper
    perl # for pod2man
  ];

  # Shebang of ffcast
  buildInputs = [ bashNonInteractive ];

  configureFlags = [ "--disable-xrectsel" ];

  postInstall =
    let
      binPath = lib.makeBinPath [
        ffmpeg-full
        gawk
        imagemagick
        xdpyinfo
        xprop
        xrectsel
        xwininfo
      ];
    in
    ''
      wrapProgram $out/bin/ffcast --prefix PATH : ${binPath}
    '';

  meta = {
    description = "Run commands on rectangular screen regions";
    homepage = "https://github.com/ropery/FFcast";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ sikmir ];
    platforms = lib.platforms.linux;
    mainProgram = "ffcast";
  };
})
