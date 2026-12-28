{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  bashNonInteractive,
  pkg-config,
  libxmu,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xclip";
  version = "0.13";

  src = fetchFromGitHub {
    owner = "astrand";
    repo = "xclip";
    rev = finalAttrs.version;
    sha256 = "0q0hmvcjlv8arhh1pzhja2wglyj6n7z209jnpnzd281kqqv4czcs";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libxmu
  ]
  # Shebangs of xclip-copyfile, xclip-cutfile and xclip-pastefile
  ++ lib.optional (lib.meta.availableOn stdenv.hostPlatform bashNonInteractive) bashNonInteractive;

  # Make AC_CHECK_LIB(Xmu, XmuClientWindow) work.
  preConfigure = lib.optionalString stdenv.hostPlatform.isStatic ''
    configureFlagsArray+=("LIBS=$("$PKG_CONFIG" --libs xmu)")
  '';

  meta = {
    description = "Tool to access the X clipboard from a console application";
    homepage = "https://github.com/astrand/xclip";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    mainProgram = "xclip";
  };
})
