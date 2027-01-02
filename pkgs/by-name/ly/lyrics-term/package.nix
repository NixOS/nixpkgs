{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  curl,
  freetype,
  dbus,
  nlohmann_json,
}:

let
  # ckdl is fetched as a source and copied into subprojects/ (the build has no network access)
  ckdl = fetchFromGitHub {
    owner = "tjol";
    repo = "ckdl";
    rev = "c9c33fe64446287215e80705545139d92a48f829";
    hash = "sha256-B1M6QBgsmV80ltyyoW4TrWRyo/dkx+U5hee2Ynn6spg=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  strictDeps = true;
  __structuredAttrs = true;
  pname = "lyrics-term";
  version = "4.0.0";

  src = fetchFromGitHub {
    owner = "vitalikr2x3";
    repo = "lyrics-term";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x7Kai8IEy76B1KLBzfNBlALkqonynrQLLIRBUvf9UN8=";
  };

  postPatch = ''
    mkdir -p subprojects
    cp -r --no-preserve=mode ${ckdl} subprojects/ckdl
    cp subprojects/packagefiles/ckdl/meson.build subprojects/ckdl/meson.build
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];
  buildInputs = [
    curl
    freetype
    dbus
    nlohmann_json
  ];

  mesonFlags = [ "-Dspicy=false" ];

  meta = {
    description = "Terminal synced lyrics for MPRIS players and the Windows media session";
    homepage = "https://github.com/vitalikr2x3/lyrics-term";
    changelog = "https://github.com/vitalikr2x3/lyrics-term/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "lyrics-term";
    platforms = lib.platforms.linux;
  };
})
