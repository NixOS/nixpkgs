{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  alsa-lib,
  libjack2,
  libpulseaudio,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "2.0.1-7";
  pname = "libsoundio";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "andrewrk";
    repo = "libsoundio";
    rev = finalAttrs.version;
    sha256 = "sha256-JQ6TH6zf1wNb4al0v5MgcR12KQL6CKSVXbf1KKJevwA=";
  };

  # cmake 4 compatibility
  postPatch = ''
    substituteInPlace CMakeLists.txt --replace-fail "cmake_minimum_required(VERSION 2.8.5)" "cmake_minimum_required(VERSION 3.10)"
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    libjack2
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libpulseaudio
    alsa-lib
  ];

  meta = {
    description = "Cross platform audio input and output";
    homepage = "http://libsound.io/";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = [ ];
  };
})
