{
  lib,
  stdenv,
  fetchFromGitHub,
  lua5_4,
  pkg-config,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bam";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "matricks";
    repo = "bam";
    rev = "v${finalAttrs.version}";
    sha256 = "13br735ig7lygvzyfd15fc2rdygrqm503j6xj5xkrl1r7w2wipq6";
  };

  nativeBuildInputs = [
    pkg-config
    python3
  ];

  buildInputs = [ lua5_4 ];

  checkPhase = "${python3.interpreter} scripts/test.py";

  strictDeps = true;

  installPhase = ''
    mkdir -p "$out/share/bam"
    cp -r docs examples tests  "$out/share/bam"
    mkdir -p "$out/bin"
    cp bam "$out/bin"
  '';

  meta = {
    description = "Yet another build manager";
    homepage = "https://github.com/matricks/bam";
    mainProgram = "bam";
    maintainers = with lib.maintainers; [
      raskin
    ];
    platforms = lib.platforms.linux;
    license = lib.licenses.zlib;
    downloadPage = "https://matricks.github.io/bam/";
  };
})
