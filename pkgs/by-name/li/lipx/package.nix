{
  lib,
  stdenv,
  fetchFromGitHub,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "lipx";
  version = "0-unstable-2026-06-04";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kylon";
    repo = "Lipx";
    rev = "4a7c43517960ce76ad954a7144affe1793e87bee";
    hash = "sha256-hSz4DsgANqSAPV7HiIQ9axlDhj0mOT2yCfcoqewfMbU=";
  };

  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail "IPSPatch.h IPSPatch.c" "IPSPatch.c"
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 lipx -t $out/bin

    runHook postInstall
  '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    printf 'hello world' > original.bin
    printf 'hello there, nixpkgs' > modified.bin
    $out/bin/lipx create original.bin modified.bin test.ips
    $out/bin/lipx apply test.ips original.bin
    cmp original_patched.bin modified.bin

    runHook postInstallCheck
  '';

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    description = "Command-line tool for creating and applying IPS patches";
    homepage = "https://github.com/kylon/Lipx";
    changelog = "https://github.com/kylon/Lipx/blob/master/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.unix;
    mainProgram = "lipx";
  };
}
