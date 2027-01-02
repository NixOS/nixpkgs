{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation {
  pname = "insert-dylib";
  version = "0-unstable-2026-11-16";

  src = fetchFromGitHub {
    owner = "Tyilo";
    repo = "insert_dylib";
    rev = "ce8b08ccc71bf3dd832b5b0c3296284dd2940f86";
    hash = "sha256-y5acUJHWbGrj9WVkxLBtMYwftMKfCfxFEQms1ZwASF4=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildPhase = ''
    runHook preBuild

    mkdir -p Products/Release
    $CC -o Products/Release/insert_dylib insert_dylib/main.c

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 Products/Release/insert_dylib -t $out/bin

    runHook postInstall
  '';

  meta = {
    description = "Command line utility for inserting a dylib load command into a Mach-O binary";
    homepage = "https://github.com/tyilo/insert_dylib";
    license = lib.licenses.mit;
    mainProgram = "insert_dylib";
    maintainers = with lib.maintainers; [ wegank ];
    platforms = lib.platforms.darwin;
  };
}
