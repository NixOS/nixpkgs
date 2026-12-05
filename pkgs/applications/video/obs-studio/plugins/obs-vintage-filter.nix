{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
}:

stdenv.mkDerivation rec {
  pname = "obs-vintage-filter";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "cg2121";
    repo = "obs-vintage-filter";
    rev = version;
    hash = "sha256-K7AxvwVLe4G+75aY430lygSRB7rMtsGi17pGzdygEac=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  # OBS's old plugin helpers give clang -stdlib=libc++ for C too, with -Werror.
  env = lib.optionalAttrs stdenv.cc.isClang {
    NIX_CFLAGS_COMPILE = "-Wno-error=unused-command-line-argument";
  };

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir $out/lib $out/share
    mv $out/obs-plugins/64bit $out/lib/obs-plugins
    rm -rf $out/obs-plugins
    mv $out/data $out/share/obs
  '';

  meta = {
    description = "OBS Studio filter where the source can be set to be black & white or sepia";
    homepage = "https://github.com/cg2121/obs-vintage-filter";
    maintainers = with lib.maintainers; [ flexiondotorg ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
}
