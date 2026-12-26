{
  lib,
  stdenv,
  fetchFromGitHub,
  gjs,
  meson,
  ninja,
  nix-update-script,
}:

stdenv.mkDerivation {
  pname = "jasmine-gjs";
  version = "3.10.1-unstable-2025-01-15";

  src = fetchFromGitHub {
    owner = "ptomato";
    repo = "jasmine-gjs";
    rev = "856465dddbd92e82e574891e1ebc79e17d7b708a";
    hash = "sha256-oXX6gURacmkMZ7h/NkNXhH1UTo7Jq8OyMP7ETtZx/NY=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    gjs
    meson
    ninja
  ];

  # The fixup phase cannot patch the `/usr/bin/env -S gjs` shebangs because no
  # host input provides `env`.
  postPatch = ''
    substituteInPlace bin/jasmine.in bin/jasmine-runner.in \
      --replace-fail "/usr/bin/env -S gjs" "${lib.getExe gjs}"
  '';

  doCheck = true;

  # Follows the default branch, which has only had fixes and an update of the
  # bundled Jasmine since the last release (3.10.1) in July 2024.
  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Jasmine test framework for GJS";
    homepage = "https://github.com/ptomato/jasmine-gjs";
    license = lib.licenses.mit;
    mainProgram = "jasmine";
    maintainers = with lib.maintainers; [ ilkecan ];
    inherit (gjs.meta) platforms;
  };
}
