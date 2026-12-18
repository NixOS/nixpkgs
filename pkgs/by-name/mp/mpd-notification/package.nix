{
  lib,
  stdenv,
  pkg-config,
  fetchFromGitHub,
  file,
  iniparser,
  ffmpeg,
  libnotify,
  libmpdclient,
  discount,
  systemdLibs,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mpd-notification";
  version = "ffmpeg-7";

  src = fetchFromGitHub {
    owner = "eworm-de";
    repo = "mpd-notification";
    rev = finalAttrs.version;
    hash = "sha256-i0671GeWj3P9c+A1NjbUqbCBbWsQUbLRVokjivjc2P0=";
  };

  nativeBuildInputs = [
    pkg-config
    discount
  ];

  buildInputs = [
    iniparser
    libnotify
    file
    ffmpeg
    libmpdclient
  ]
  ++ lib.optionals (lib.meta.availableOn stdenv.hostPlatform systemdLibs) [
    systemdLibs
  ];

  makeFlags = [
    "CC=${stdenv.cc.targetPrefix}cc"
    "DESTDIR=${placeholder "out"}"
  ];

  postInstall = ''
    mv $out/usr/* $out
    rmdir $out/usr
  '';

  postPatch = ''
    substituteInPlace systemd/mpd-notification.service --replace-fail /usr $out
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Notifications for mpd";
    homepage = "https://github.com/eworm-de/mpd-notification";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      CaitlinDavitt
      fazzi
      matthiasbeyer
    ];
    platforms = lib.platforms.unix;
    mainProgram = "mpd-notification";
  };
})
