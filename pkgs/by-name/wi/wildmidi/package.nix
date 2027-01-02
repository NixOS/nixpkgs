{
  lib,
  stdenv,
  fetchFromGitHub,
  writeTextFile,
  cmake,
  alsa-lib,
  freepats,
  testers,
}:

let
  defaultCfgPath = "${placeholder "out"}/etc/wildmidi/wildmidi.cfg";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "wildmidi";
  version = "0.5.2";

  src = fetchFromGitHub {
    owner = "Mindwerks";
    repo = "wildmidi";
    tag = "wildmidi-${finalAttrs.version}";
    hash = "sha256-462Wb5xed5fqCxingIjF8YaWtrlM0DWmbHqTE0L7L6A=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = lib.optionals stdenv.buildPlatform.isLinux [
    alsa-lib
  ];

  strictDeps = true;

  cmakeFlags = [
    "-DWILDMIDI_CFG=${defaultCfgPath}"
  ];

  postInstall =
    let
      defaultCfg = writeTextFile {
        name = "wildmidi.cfg";
        text = ''
          dir ${freepats}
          source ${freepats}/freepats.cfg
        '';
      };
    in
    ''
      mkdir -p "$(dirname ${defaultCfgPath})"
      ln -s ${defaultCfg} ${defaultCfgPath}
    '';

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Software MIDI player and library";
    mainProgram = "wildmidi";
    longDescription = ''
      WildMIDI is a simple software midi player which has a core softsynth
      library that can be use with other applications.
    '';
    homepage = "https://wildmidi.sourceforge.net/";
    # The library is LGPLv3, the wildmidi executable is GPLv3
    license = lib.licenses.lgpl3;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.bjornfor ];
    pkgConfigModules = [ "wildmidi" ];
    cmakeConfigModules = [ "WildMidi" ];
  };
})
