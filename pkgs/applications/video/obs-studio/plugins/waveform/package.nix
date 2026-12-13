{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  obs-studio,
  pkg-config,
  fftwFloat,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "waveform";
  version = "1.8.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    fetchSubmodules = true;
    owner = "phandasm";
    repo = "waveform";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Bg1n1yV4JzNFEXFNayNa1exsSZhmRJ0RLHDjLWmqGZE=";
  };

  postPatch = ''
    substituteInPlace \
      src/source.hpp src/source.cpp src/source_generic.cpp \
      src/source_avx2.cpp src/source_avx.cpp \
      --replace-fail circlebuf deque
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  postFixup = ''
    mkdir -p $out/lib $out/share/obs/obs-plugins
    mv $out/${finalAttrs.pname}/bin/64bit $out/lib/obs-plugins
    mv $out/${finalAttrs.pname}/data $out/share/obs/obs-plugins/${finalAttrs.pname}
    rm -rf $out/${finalAttrs.pname}
  '';

  buildInputs = [
    obs-studio
    fftwFloat
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Audio spectral analysis plugin for OBS";
    homepage = "https://github.com/phandasm/waveform";
    maintainers = with lib.maintainers; [
      matthewcroughan
      mistyttm
    ];
    license = lib.licenses.gpl3;
    # Hard coded x86_64 support
    platforms = [ "x86_64-linux" ];
  };
})
