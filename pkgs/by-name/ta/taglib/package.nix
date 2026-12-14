{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  utf8cpp,
  zlib,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "taglib";
  version = "2.3.2";

  src = fetchFromGitHub {
    owner = "taglib";
    repo = "taglib";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8q7goHzzAfiqjy+l1gtSVhiLIuwzbcKa3qywtnj1f9s=";
  };

  strictDeps = true;

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    zlib
    utf8cpp
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
  ];

  preFixup = ''
    patchShebangs --build $out/bin/taglib-config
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
    homepage = "https://taglib.org/";
    description = "Library for reading and editing audio file metadata";
    mainProgram = "taglib-config";
    longDescription = ''
      TagLib is a library for reading and editing the meta-data of several
      popular audio formats. Currently it supports both ID3v1 and ID3v2 for MP3
      files, Ogg Vorbis comments and ID3 tags and Vorbis comments in FLAC, MPC,
      Speex, WavPack, TrueAudio, WAV, AIFF, MP4 and ASF files.
    '';
    license = with lib.licenses; [
      lgpl21Only
      mpl11
    ];
    teams = [ lib.teams.kodi ];
    pkgConfigModules = [
      "taglib"
      "taglib_c"
    ];
    cmakeConfigModules = [
      "taglib"
    ];
    platforms = lib.platforms.all;
  };
})
