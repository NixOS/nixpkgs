{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  nix-update-script,
}:

stdenv.mkDerivation {
  pname = "debugcc";
  version = "0.1.0-unstable-2026-07-23";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "linux-msm";
    repo = "debugcc";
    rev = "9d4254e95b073aec3dc8621d024f74369c2cffe4";
    hash = "sha256-nQPgZuzpnco/MKcoO8tp3kDncN0QFCa8IeTTJsjyIC0=";
  };

  nativeBuildInputs = [
    meson
    ninja
  ];

  mesonFlags = [ "-Ddynamic-linking=true" ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch=master" ];
  };

  meta = {
    description = "Qualcomm clock and register debugging tool";
    homepage = "https://github.com/linux-msm/debugcc";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = lib.platforms.linux;
    mainProgram = "debugcc";
  };
}
