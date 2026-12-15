{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-source-record";
  version = "0.4.8";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-source-record";
    tag = finalAttrs.version;
    hash = "sha256-EykXa+7iVTnyCbT8rmadF3OP9Dmc1A4zxi4RukhuZ8s=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  env.NIX_CFLAGS_COMPILE = toString [ "-Wno-error=deprecated-declarations" ];

  cmakeFlags = [ (lib.cmakeBool "BUILD_OUT_OF_TREE" true) ];

  postInstall = ''
    rm -rf $out/{data,obs-plugins}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio plugin to make sources available to record via a filter";
    homepage = "https://github.com/exeldro/obs-source-record";
    maintainers = with lib.maintainers; [
      robbins
      elzorrorebelde
      mistyttm
    ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
