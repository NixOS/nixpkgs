{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  fetchurl,
  automake,
  autoconf,
  cmake,
  coreutils,
  gnugrep,
  gnused,
  gawk,
  versionCheckHook,
  bashInteractive,
  nix-update-script,
}:

let
  bootFile =
    version:
    if stdenv.hostPlatform.isUnix && stdenv.hostPlatform.isx86_64 then
      fetchurl {
        url = "https://smlnj.cs.uchicago.edu/dist/working/${version}/boot.amd64-unix.tgz";
        hash = "sha256-OxHaKLCvsnYT/RFKNxJ4V7i1bL+6I4/etUxEin0YYMU=";
      }
    else if stdenv.hostPlatform.isUnix && stdenv.hostPlatform.isAarch64 then
      fetchurl {
        url = "https://smlnj.cs.uchicago.edu/dist/working/${version}/boot.arm64-unix.tgz";
        hash = "sha256-xt6KLzdf4o0XfBkdgRYJbuJYbyBJFrP5fkQmXKwYllY=";
      }
    else
      throw "Unsupported host platform: ${stdenv.hostPlatform.config}";
in

stdenv.mkDerivation (finalAttrs: {
  pname = "smlnj";
  version = "2026.4";

  src = fetchFromGitHub {
    owner = "smlnj";
    repo = "smlnj";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PAX5o4bdj5RqEQK2Dt9YE0T8paJpYvUlXCtkuBs5HzY=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    autoconf
    automake
    cmake
  ];

  __structuredAttrs = true;
  strictDeps = true;

  dontUseCmakeConfigure = true;

  postPatch = ''
    substituteInPlace config/_ml-build \
      --replace-fail '#!@SHELL@' '#!${lib.getExe bashInteractive}'
  '';

  buildPhase = ''
    runHook preBuild

    unpackFile ${bootFile finalAttrs.version}
    mkdir -pv $out/bin $out/lib bin lib
    ln -s ${finalAttrs.passthru.llvm}/bin/llvm-config     bin/llvm-config
    ln -s ${finalAttrs.passthru.llvm}/bin/llvm-config     $out/bin/llvm-config
    ln -s ${finalAttrs.passthru.llvm}/lib/libCFGCodeGen.a lib/libCFGCodeGen.a
    ln -s ${finalAttrs.passthru.llvm}/lib/libCFGCodeGen.a $out/lib/libCFGCodeGen.a

    ./build.sh -install $out

    rm $out/bin/llvm-config $out/lib/libCFGCodeGen.a

    runHook postBuild
  '';

  postInstall = ''
    substituteInPlace $out/bin/.run-sml \
      --replace-fail basename ${lib.getExe' coreutils "basename"} \
      --replace-fail grep ${lib.getExe gnugrep} \
      --replace-fail sed ${lib.getExe gnused}
    substituteInPlace $out/bin/ml-build \
      --replace-fail basename ${lib.getExe' coreutils "basename"} \
      --replace-fail cat ${lib.getExe' coreutils "cat"}
    substituteInPlace $out/bin/ml-makedepend \
      --replace-fail rm ${lib.getExe' coreutils "rm"} \
      --replace-fail cat ${lib.getExe' coreutils "cat"} \
      --replace-fail awk ${lib.getExe gawk}
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "@SMLversion";
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };

    llvm = callPackage ./llvm.nix { inherit (finalAttrs) src version; };
  };

  meta = {
    description = "Standard ML of New Jersey, a Standard ML compiler";
    homepage = "https://smlnj.org";
    downloadPage = "https://smlnj.org/dist/working/${finalAttrs.version}/install.html";
    changelog = "https://smlnj.org/dist/working/${finalAttrs.version}/README.html";
    license = lib.licenses.bsd3;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [
      skyesoss
      poz
    ];
    mainProgram = "sml";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    broken = !(stdenv.buildPlatform.canExecute stdenv.hostPlatform);
  };
})
