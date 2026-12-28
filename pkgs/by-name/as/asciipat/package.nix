{
  lib,
  stdenv,
  cmake,
  pkg-config,
  fetchFromGitHub,
  libx11,
  libxi,
  libpulseaudio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "asciipat";
  version = "1.7-unstable-2022-05-02";

  src = fetchFromGitHub {
    owner = "msokalski";
    repo = "ascii-patrol";
    rev = "bd3bd7c4eebddc90c3aa793b14b4a9ff11b2637c";
    hash = "sha256-0AuZE9s8BJ6QflF0vZ9BN707sT0k/mWc8QYlUAu2lII=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    libx11
    libxi
    libpulseaudio
  ];

  # The 1.7 release predates the CMake build
  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };
  __structuredAttrs = true;
  strictDeps = true;

  meta = {
    description = "ASCII terminal game inspired by Moon Patrol";
    homepage = "https://github.com/msokalski/ascii-patrol";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "asciipat";
    maintainers = with lib.maintainers; [ Joey574 ];
  };
})
