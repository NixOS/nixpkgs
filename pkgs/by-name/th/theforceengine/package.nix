{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  SDL2_image,
  cmake,
  libx11,
  pkg-config,
  rtmidi,
  zenity,
  withEditor ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "theforceengine";
  version = "1.22.420";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "TheForceEngine";
    repo = "TheForceEngine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8JhaCIJgyaikoDLesshKiIhOO6OFis0xBYDq4vio4F4=";
  };

  # use nix store path instead of hardcoded /usr/share for support data
  # use zenity from nix store
  postPatch = ''
    substituteInPlace TheForceEngine/TFE_FileSystem/paths-posix.cpp \
      --replace-fail "/usr/share" "$out/share"
    substituteInPlace TheForceEngine/TFE_Ui/portable-file-dialogs.h \
      --replace-fail 'check_program("zenity")' 'check_program("${lib.getExe zenity}")' \
      --replace-fail 'flags(flag::has_zenity) ? "zenity"' 'flags(flag::has_zenity) ? "${lib.getExe zenity}"'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_image
    libx11
    rtmidi
  ];

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_EDITOR" withEditor)
  ];

  hardeningDisable = [ "format" ];

  meta = {
    description = "Modern \"Jedi Engine\" replacement supporting Dark Forces, mods, and in the future, Outlaws";
    homepage = "https://theforceengine.github.io";
    changelog = "https://github.com/TheForceEngine/TheForceEngine/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ devusb ];
    platforms = lib.platforms.linux;
    mainProgram = "theforceengine";
  };
})
