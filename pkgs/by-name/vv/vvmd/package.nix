{
  lib,
  stdenv,
  fetchFromGitLab,
  c-ares,
  curl,
  glib,
  libphonenumber,
  meson,
  mobile-broadband-provider-info,
  modemmanager,
  ninja,
  pkg-config,
  protobuf,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "vvmd";
  # Unstable includes systemd user units
  version = "1.1-unstable-2026-02-10";

  src = fetchFromGitLab {
    owner = "kop316";
    repo = "vvmd";
    rev = "066f88db28a8268981e9739fd01227bae233a89b";
    hash = "sha256-00ajwk8RveGPw6yuqD2bK43/ObvOteGpJ9yHcX+oBr8=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    c-ares
    curl
    glib
    libphonenumber
    mobile-broadband-provider-info
    modemmanager
    protobuf
  ];

  postPatch = ''
    substituteInPlace "data/meson.build" --replace-fail \
      "prefix / libdir / 'systemd/user'" "'${placeholder "out"}/share/systemd/user'"
  '';

  __structuredAttrs = true;

  meta = {
    description = "Visual Voicemail Daemon";
    homepage = "https://gitlab.com/kop316/vvmd";
    mainProgram = "vvmd";
    license = with lib.licenses; [ gpl2Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
  };
})
