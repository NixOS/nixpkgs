{
  lib,
  stdenv,
  fetchFromGitHub,
  bison,
  flex,
  meson,
  ninja,
  pkg-config,
  libpng,
  versionCheckHook,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "elf-tools";
  version = "0-unstable-2026-07-20";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "nunuhara";
    repo = "elf-tools";
    rev = "13a547da3ef7415368e99fb55a018e7e9f650d20";
    fetchSubmodules = true;
    hash = "sha256-LpzvyGroYMazn+tUBUhnG5CHDJox+ZqOEtaVSnMRPvY=";
  };

  postPatch = ''
    substituteInPlace version.h.in \
      --replace-fail "@VCS_TAG@" "${finalAttrs.version}"
  '';

  nativeBuildInputs = [
    bison
    flex
    meson
    ninja
    pkg-config
  ];

  buildInputs = [ libpng ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Tools for viewing and editing file formats used in elf and Silky's games";
    homepage = "https://github.com/nunuhara/elf-tools";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "elf";
    platforms = lib.platforms.unix;
  };
})
