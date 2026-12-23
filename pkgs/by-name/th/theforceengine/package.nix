{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  SDL2_image,
  cmake,
  libogg,
  libtheora,
  libvorbis,
  libx11,
  nix-update-script,
  pkg-config,
  rtmidi,
  xdg-utils,
  zenity,
  withEditor ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "theforceengine";
  version = "1.30.100";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "TheForceEngine";
    repo = "TheForceEngine";
    tag = "v.${finalAttrs.version}";
    hash = "sha256-z8yQS8FfbrhI6ZyaGBYAAkqd+jsIXtW70b8HZ4Fumik=";
  };

  # use nix store path instead of hardcoded /usr/share for support data
  # use zenity from nix store
  # upstream's gitVersion.h is stale
  postPatch = ''
    substituteInPlace TheForceEngine/TFE_FileSystem/paths-posix.cpp \
      --replace-fail "/usr/share" "$out/share"
    substituteInPlace TheForceEngine/TFE_Ui/portable-file-dialogs.h \
      --replace-fail 'check_program("zenity")' 'check_program("${lib.getExe zenity}")' \
      --replace-fail 'flags(flag::has_zenity) ? "zenity"' 'flags(flag::has_zenity) ? "${lib.getExe zenity}"'
    substituteInPlace TheForceEngine/TFE_System/system.cpp \
      --replace-fail 'execlp("xdg-open"' 'execlp("${lib.getExe' xdg-utils "xdg-open"}"'
    echo 'const char c_gitVersion[] = "${finalAttrs.version}";' > TheForceEngine/gitVersion.h
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_image
    libogg
    libtheora
    libvorbis
    libx11
    rtmidi
  ];

  cmakeFlags = [
    (lib.cmakeBool "ENABLE_EDITOR" withEditor)
    (lib.cmakeBool "ENABLE_OGV_CUTSCENES" true)
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex=v\\.?(.*)"
    ];
  };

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
