{
  lib,
  stdenv,
  fetchFromGitHub,
  libGL,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "parallel-dc";
  version = "0-unstable-2026-12-29";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "parallel-dc";
    rev = "5695678b0cff81e62d272eee8d9e8c36645c08e1";
    hash = "sha256-uK7dl0FHUS3dccIua6IfNql2eGPA76WqSd0g1DJR7tM=";
  };

  extraBuildInputs = [ libGL ];

  makefile = "Makefile";
  makeFlags = [
    # Upstream appends this to "0.1"
    "GIT_VERSION=-${builtins.substring 0 7 finalAttrs.src.rev}"
  ]
  # Upstream builds for Intel on darwin unless told otherwise
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ "arch=arm" ];

  meta = {
    description = "Port of Flycast to libretro (ParaLLEl DC)";
    homepage = "https://github.com/libretro/parallel-dc";
    license = with lib.licenses; [
      gpl2Plus
      gpl3Only # xBRZ
    ];
  };
})
