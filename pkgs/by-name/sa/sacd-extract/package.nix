{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  libxml2
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sacd-extract";
  version = "0.3.9.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sacd-ripper";
    repo = "sacd-ripper";
    tag = finalAttrs.version;
    hash = "sha256-2nHeXcUXr+YHRmu9L+OA3eqZthUCas+VDLswUCXsxbg=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ libxml2 ];

  sourceRoot = "${finalAttrs.src.name}/tools/sacd_extract";
  env.NIX_CFLAGS_COMPILE = "-Wno-incompatible-pointer-types";

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "cmake_minimum_required(VERSION 2.6)" "cmake_minimum_required(VERSION 3.5)"
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 sacd_extract -t $out/bin

    runHook postInstall
  '';

  meta = {
    description = "Extract DSD files from an SACD image";
    homepage = "https://sacd-ripper.github.io/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ atraphaxiae ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "sacd_extract";
  };
})
