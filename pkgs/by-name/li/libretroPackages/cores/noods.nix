{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "noods";
  version = "0-unstable-2026-06-28";

  src = fetchFromGitHub {
    owner = "jonian";
    repo = "libretro-noods";
    rev = "9a2665306927ede64f4b5c109df79f4015607dbc";
    hash = "sha256-hr5nicSSzApmkgEjtyfn9DPtKrez/nVDiRv2VfMzzPM=";
  };

  makeFlags = [ "GIT_VERSION=${builtins.substring 0 7 finalAttrs.src.rev}" ];

  meta = {
    description = "Port of NooDS to libretro";
    homepage = "https://github.com/jonian/libretro-noods";
    license = lib.licenses.gpl3Plus;
  };
})
