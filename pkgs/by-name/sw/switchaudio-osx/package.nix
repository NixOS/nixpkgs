{
  lib,
  stdenv,
  fetchFromGitHub,
  xcbuildHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "switchaudio-osx";
  version = "1.2.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "deweller";
    repo = "switchaudio-osx";
    tag = finalAttrs.version;
    hash = "sha256-AZJn5kHK/al94ONfIHcG+W0jyMfgdJkIngN+PVj+I44=";
  };

  nativeBuildInputs = [ xcbuildHook ];

  patches = [
    # Patch to fix running on earlier version of macOS
    # https://github.com/deweller/switchaudio-osx/pull/65
    ./001-macos-legacy-support.patch
  ];

  installPhase = ''
    runHook preInstall

    # for some reason binary is located in Products/ rather than in build/
    install -Dm755 Products/Release/SwitchAudioSource $out/bin/SwitchAudioSource

    runHook postInstall
  '';

  meta = {
    description = "Command-line utility to manage audio input/output devices on macOS";
    homepage = "https://github.com/deweller/switchaudio-osx";
    changelog = "https://github.com/deweller/switchaudio-osx/releases/tag/${finalAttrs.version}";
    mainProgram = "SwitchAudioSource";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ taranarmo ];
    platforms = lib.platforms.darwin;
  };
})
