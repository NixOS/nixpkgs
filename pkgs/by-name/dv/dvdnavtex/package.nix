{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  pkg-config,
  libdvdread,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dvdnavtex";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "CraigWatt";
    repo = "dvdnavtex";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SsISVM6tUAursWxcxG8BmwUwJoAhKL3BYfoyTjeTXz0=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libdvdread ];

  makeFlags = [
    "CC=${stdenv.cc.targetPrefix}cc"
    "PREFIX=$(out)"
  ];

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck

    test "$("$out/bin/dvdnavtex" --version)" = "dvdnavtex ${finalAttrs.version}"
    "$out/bin/dvdnavtex" --help | grep -F 'DVD_DIRECTORY'
    test -s "$out/share/man/man1/dvdnavtex.1" || test -s "$out/share/man/man1/dvdnavtex.1.gz"
    mkdir empty
    if "$out/bin/dvdnavtex" empty > log 2>&1; then
      exit 1
    fi
    grep -F 'Cannot read DVD title table' log

    runHook postInstallCheck
  '';

  passthru.tests.extraction = callPackage ./test.nix {
    dvdnavtex = finalAttrs.finalPackage;
  };

  meta = {
    description = "Extract DVD-Video titles as VOB files and count navigation packets";
    homepage = "https://github.com/CraigWatt/dvdnavtex";
    changelog = "https://github.com/CraigWatt/dvdnavtex/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ CraigWatt ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "dvdnavtex";
  };
})
