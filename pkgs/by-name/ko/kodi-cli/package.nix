{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  curl,
  bash,
  bashNonInteractive,
  jq,
  yt-dlp,
  zenity,
}:

stdenv.mkDerivation rec {
  pname = "kodi-cli";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "nawar";
    repo = "kodi-cli";
    rev = version;
    sha256 = "0f9wdq2fg8hlpk3qbjfkb3imprxkvdrhxfkcvr3dwfma0j2yfwam";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];
  # Shebangs of kodi-cli and playlist_to_kodi
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    mkdir -p $out/bin
    cp -a kodi-cli $out/bin
    wrapProgram $out/bin/kodi-cli --prefix PATH : ${
      lib.makeBinPath [
        curl
        bash
      ]
    }
    cp -a playlist_to_kodi $out/bin
    wrapProgram $out/bin/playlist_to_kodi --prefix PATH : ${
      lib.makeBinPath [
        curl
        bash
        zenity
        jq
        yt-dlp
      ]
    }
  '';

  meta = {
    homepage = "https://github.com/nawar/kodi-cli";
    description = "Kodi/XBMC bash script to send Kodi commands using JSON RPC. It also allows sending YouTube videos to Kodi";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.pstn ];
  };
}
