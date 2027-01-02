{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-vintage-filter";
  version = "1.0.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cg2121";
    repo = "obs-vintage-filter";
    tag = finalAttrs.version;
    hash = "sha256-K7AxvwVLe4G+75aY430lygSRB7rMtsGi17pGzdygEac=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  # OBS's old plugin helpers give clang -stdlib=libc++ for C too, with -Werror.
  env = lib.optionalAttrs stdenv.cc.isClang {
    NIX_CFLAGS_COMPILE = "-Wno-error=unused-command-line-argument";
  };

  cmakeFlags = [
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio filter where the source can be set to be black & white or sepia";
    homepage = "https://github.com/cg2121/obs-vintage-filter";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
