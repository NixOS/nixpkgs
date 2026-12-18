{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation {
  pname = "subprocess-h";
  version = "0-unstable-2026-08-14"; # commit date of the rev below

  src = fetchFromGitHub {
    owner = "sheredom";
    repo = "subprocess.h";
    rev = "0d76f78ff8b56d1240ffe6571d689c5e26299527";
    hash = "sha256-RlkeMQgdrjuSHz3bedoke5RhjHVy/TJmhsZcPJ6Wr9o=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 subprocess.h $out/include/subprocess.h
    runHook postInstall
  '';

  meta = {
    description = "Single-header process launching library for C and C++";
    homepage = "https://github.com/sheredom/subprocess.h";
    maintainers = with lib.maintainers; [ vuimuich ];
    license = lib.licenses.unlicense;
    platforms = lib.platforms.all;
  };
}
