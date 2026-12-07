{
  stdenv,
  lib,
  fetchFromGitHub,
  gitMinimal,
  uradvd,
  versionCheckHook,
}:

stdenv.mkDerivation {
  pname = "uradvd";
  version = "r26-1e64364d";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "freifunk-gluon";
    repo = "uradvd";
    rev = "1e64364d323acb8c71285a6fb85d384334e7007d";
    deepClone = true;
    leaveDotGit = false;
    hash = "sha256-/FgXd6CxOa/YAvRmGq/hVrTwYl6CSUAUmS1olaFgYn0=";
    postCheckout = ''
      make -C"$out" version | grep "Version: " | sed 's/Version: //p' | tee "$out"/VERSION
    '';
  };

  strictDeps = true;

  preConfigure = ''
    appendToVar makeFlags "VERSION=$(<VERSION)"
  '';

  installPhase = ''
    runHook preInstall

    install -D --mode=0755 uradvd -t "$out/bin"

    runHook postInstall
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  meta = {
    description = "Tiny IPv6 Router Advertisement Daemon";
    homepage = "https://github.com/freifunk-gluon/uradvd";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ aiyion ];
    mainProgram = "uradvd";
  };
}
