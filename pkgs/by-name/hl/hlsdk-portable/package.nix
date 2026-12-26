{
  lib,
  fetchFromGitHub,
  stdenv,
  wafHook,
  python3,
}:

stdenv.mkDerivation {
  pname = "hlsdk-portable";

  # Taken from build script: https://github.com/FWGS/hlsdk-portable/blob/afe7d33e15c75fa61fc5a8e287bc484146e7c377/wscript#L10
  version = "2.4";

  src = fetchFromGitHub {
    owner = "FWGS";
    repo = "hlsdk-portable";
    fetchSubmodules = true;
    rev = "b562490665c48d273f352d62228577cd003c4d92";
    hash = "sha256-2kheJGuR4fdqdRPFdITSIybzOz8W4V+vQmtWIg2j1g4=";
  };

  nativeBuildInputs = [
    python3
    wafHook
  ];

  dontAddPrefix = true;

  wafConfigureFlags = [ "-T release" ] ++ lib.optionals stdenv.buildPlatform.is64bit [ "-8" ];

  wafInstallFlags = [ "--destdir=${placeholder "out"}" ];

  meta = {
    homepage = "https://github.com/FWGS/hlsdk-portable";
    description = "Portable crossplatform Half-Life SDK for GoldSource and Xash3D engines";
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      r4v3n6101
      reylak
    ];
  };
}
