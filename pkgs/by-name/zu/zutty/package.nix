{
  lib,
  stdenv,
  fetchgit,
  pkg-config,
  freetype,
  wafHook,
  python3,
  libxmu,
  glew,
  ucs-fonts,
  nixosTests,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "zutty";
  version = "0.20";

  src = fetchgit {
    url = "https://git.hq.sig7.se/zutty.git";
    rev = "fcd49a4cdc3782c46e8b7adda4bfc8480352fca5";
    hash = "sha256-TLRAZyWBB7Vf1ipwYvatRGGlAXCKOqy6GHL0aGpDyHY=";
  };

  postPatch =
    let
      fontpaths = [
        "/run/current-system/sw/share/X11/fonts" # available if fonts.fontDir.enable = true
        "${ucs-fonts}/share/fonts"
      ];
    in
    ''
      substituteInPlace src/options.h \
        --replace-fail /usr/share/fonts ${builtins.concatStringsSep ":" fontpaths}
    '';

  nativeBuildInputs = [
    pkg-config
    wafHook
    python3
  ];

  buildInputs = [
    freetype
    libxmu
    glew
  ];

  passthru = {
    tests = lib.optionalAttrs stdenv.hostPlatform.isLinux {
      default = nixosTests.terminal-emulators.zutty;
    };
  };

  meta = {
    homepage = "https://tomscii.sig7.se/zutty/";
    description = "X terminal emulator rendering through OpenGL ES Compute Shaders";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.rolfschr ];
    platforms = lib.platforms.linux;
  };
})
