{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore rec {
  core = "mrboom";
  version = "0-unstable-2026-12-03";

  src = fetchFromGitHub {
    owner = "Javanaise";
    repo = "mrboom-libretro";
    rev = "92d4edc59cfb2ee184c34bc7ebbe97eb3dbbefd2";
    hash = "sha256-mBi7R+wJLZdWw5QV7UH7SagL9dKHXo7p+yiDginLr2o=";
    fetchSubmodules = true;
  };

  makefile = "Makefile";
  makeFlags = [ "GIT_VERSION=${builtins.substring 0 7 src.rev}" ];

  meta = {
    description = "Port of Mr.Boom to libretro";
    homepage = "https://github.com/Javanaise/mrboom-libretro";
    license = lib.licenses.mit;
  };
}
