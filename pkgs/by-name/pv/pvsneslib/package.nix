{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pvsneslib";
  version = "4.8.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "alekmaul";
    repo = "pvsneslib";
    tag = finalAttrs.version;
    hash = "sha256-buk4U/h65tnIl0obEXz6E8iS8CuEsX6+IGKZHRb7YyQ=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    # tcc's configure finds the C compiler with `which cc`, falling back to gcc
    which
  ];

  # CMake is only used for the bundled wla-dx, through upstream's Makefile
  dontConfigure = true;

  # gfx4snes and snestools fail with -Werror=format-security
  hardeningDisable = [ "format" ];

  # Link dynamically and use the compiler from stdenv. CC cannot be set through
  # makeFlags, as it would also replace the SNES compiler used for the library.
  postPatch = ''
    substituteInPlace tools/{816-opt,bin2txt,constify,fnt4snes,gfx2snes,gfx4snes,smconv,snesromusage,snestools,tmx2snes}/Makefile \
      --replace-fail ':= gcc' ':= cc' \
      --replace-fail ' -static' ""

    substituteInPlace tools/snesbrr/makeinclude \
      --replace-fail 'CC = gcc' 'CC = cc' \
      --replace-fail 'CXX = g++' 'CXX = c++' \
      --replace-fail '-static -static-libgcc -static-libstdc++ ' ""
  '';

  preBuild = ''
    export PVSNESLIB_HOME=$PWD
  '';

  # Same files as upstream's release target, without the VS Code template
  installPhase = ''
    runHook preInstall

    mkdir -p $out/pvsneslib
    cp -r devkitsnes snes-examples $out
    cp -r pvsneslib/{include,lib,pvsneslib_*.txt} $out/pvsneslib

    runHook postInstall
  '';

  stripDebugList = [ "devkitsnes" ];

  doInstallCheck = true;

  # Build an example against the installed SDK
  installCheckPhase = ''
    runHook preInstallCheck

    mkdir hello_world
    cp -r $out/snes-examples/hello_world/{Makefile,src} hello_world
    chmod -R u+w hello_world
    rm hello_world/src/*.obj
    PVSNESLIB_HOME=$out make -C hello_world
    test -s hello_world/hello_world.sfc

    runHook postInstallCheck
  '';

  meta = {
    description = "Free and open source development kit for the Nintendo SNES";
    homepage = "https://github.com/alekmaul/pvsneslib";
    changelog = "https://github.com/alekmaul/pvsneslib/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ soyouzpanda ];
    platforms = lib.platforms.all;
  };
})
