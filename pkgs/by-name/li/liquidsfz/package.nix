{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  xz,
  libsndfile,
  libjack2,
  readline,
  lv2,
  libGL,
  libx11,
  libxext,
  libxrandr,
  libxcursor,
  zenity,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liquidsfz";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "swesterfeld";
    repo = "liquidsfz";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-5fBz4qM1YfH34/sYGiluV2KeCMdi4zjlPwNAajnD+Zw=";
  };

  outputs = [
    "out"
    "dev"
  ];

  # The LV2 UI looks for its file dialog helpers in /usr/bin.
  # Ship zenity; kdialog (preferred under Plasma) and yad are used if installed system-wide.
  postPatch = ''
    substituteInPlace lv2/filedialog.cc \
      --replace-fail '"/usr/bin/zenity"' '"${lib.getExe zenity}"' \
      --replace-fail '"/usr/bin/kdialog"' '"/run/current-system/sw/bin/kdialog"' \
      --replace-fail '"/usr/bin/yad"' '"/run/current-system/sw/bin/yad"'
  '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    xz
  ];

  buildInputs = [
    libsndfile
    libjack2
    readline
    lv2
    libGL
    libx11
    libxext
    libxrandr
    libxcursor
  ];

  # upstream defaults to a static-only library
  configureFlags = [
    "--enable-shared"
    "--disable-static"
  ];

  strictDeps = true;
  __structuredAttrs = true;
  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sampler library and JACK/LV2 sampler for the SFZ format";
    homepage = "https://github.com/swesterfeld/liquidsfz";
    changelog = "https://github.com/swesterfeld/liquidsfz/blob/${finalAttrs.src.tag}/NEWS";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ eymeric ];
    mainProgram = "liquidsfz";
    platforms = lib.platforms.linux;
  };
})
