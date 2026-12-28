{
  stdenv,
  lib,
  fetchFromGitHub,
  makeWrapper,

  autoreconfHook,
  autoconf-archive,
  pkg-config,

  cairo,
  glib,
  libnotify,
  rofi-unwrapped,

  x11Support ? true,
  xclip,
  xdotool,

  waylandSupport ? true,
  wl-clipboard,
  wtype,

  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rofi-emoji";
  version = "4.2.0";

  src = fetchFromGitHub {
    owner = "Mange";
    repo = "rofi-emoji";
    rev = "v${finalAttrs.version}";
    hash = "sha256-PrL/fF+ss1D1RMmJD5ezdxYOew9OlY5jMfa9A1yV1VM=";
  };

  configureFlags = [
    "--with-rofi-plugindir=${placeholder "out"}/lib/rofi"
  ];

  postFixup = ''
    wrapProgram $out/share/rofi-emoji/clipboard-adapter.sh \
     --prefix PATH ":" ${
       lib.makeBinPath (
         [
           libnotify
         ]
         ++ lib.optionals waylandSupport [
           wl-clipboard
           wtype
         ]
         ++ lib.optionals x11Support [
           xclip
           xdotool
         ]
       )
     }
  '';

  nativeBuildInputs = [
    autoreconfHook
    autoconf-archive
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    cairo
    glib
    rofi-unwrapped
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Emoji selector plugin for Rofi";
    homepage = "https://github.com/Mange/rofi-emoji";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      cole-h
      Mange
    ];
    platforms = lib.platforms.linux;
  };
})
