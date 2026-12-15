{
  lib,
  stdenv,
  fetchFromGitHub,
  xbitmaps,
  libx11,
  imake,
  gccmakedep,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xmountains";
  version = "2.15";

  src = fetchFromGitHub {
    owner = "spbooth";
    repo = "xmountains";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xAXEa2QQgWR88o6Zx9ZtXXFYerJByqQ1FojaVkru/O8=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    xbitmaps
    libx11
  ];

  nativeBuildInputs = [
    imake
    gccmakedep
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 xmountains -t $out/bin

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-h";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "X11 based fractal landscape generator";
    homepage = "https://spbooth.github.io/xmountains";
    changelog = "https://github.com/spbooth/xmountains/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.hpndSellVariant;
    maintainers = with lib.maintainers; [
      djanatyn
      ulysseszhan
    ];
    mainProgram = "xmountains";
  };
})
