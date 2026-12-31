{
  lib,
  stdenv,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "mesen2";
  version = "0-unstable-2026-12-20";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "MesenCE";
    rev = "355db60085898d413a5283b754295bc4419b4b69";
    hash = "sha256-NSRznKRskR2wzA35a7i8GOiFoOG6ABLjdDPTgktfVkU=";
  };

  # platform=osx needs xcodebuild and targets x86_64 by default
  makeFlags = lib.optionals stdenv.hostPlatform.isDarwin [ "platform=" ];

  meta = {
    description = "Port of MesenCE to libretro";
    homepage = "https://github.com/libretro/MesenCE";
    license = lib.licenses.gpl3Plus;
  };
}
