{
  lib,
  buildGoModule,
  fetchFromGitHub,
  gnumake,
  pkg-config,
  gtk3,
  rubyPackages,
  tor,
  mumble,
  installShellFiles,
  wrapGAppsHook3,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "wahay";
  version = "0.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "digitalautonomy";
    repo = "wahay";
    tag = "v${finalAttrs.version}";
    hash = "sha256-59gVGDElIs+OQ/ELwOFjz6YqG18iHqoa2yYF2Ddi0/o=";
  };

  vendorHash = "sha256-w8lUnvy5dPMHWbzyyTq9Q/kE/4vSuOHffaY9CeasvQ0=";

  buildInputs = [
    gtk3
  ];

  nativeBuildInputs = [
    gnumake
    pkg-config
    rubyPackages.sass
    installShellFiles
    wrapGAppsHook3
  ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  # Avoid Git invocation: Remove assignments starting with ‘$(shell git’
  postPatch = ''
    sed -E -i \
      -e '/^\w+\s*[+:]?=\s*\$\(shell\s+git\>/d' \
      Makefile
  '';

  buildPhase = ''
    runHook preBuild
    make TAG_VERSION=v${finalAttrs.version} \
         BUILD_TIMESTAMP="$(date -u -d "@$SOURCE_DATE_EPOCH" '+%Y-%m-%d %H:%M:%S')" \
         build
    runHook postBuild
  '';

  preCheck = ''
    substituteInPlace hosting/{certificate,servers,service}_test.go \
      --replace-fail \
        /tmp/wahay \
        "$TMPDIR/wahay"
  ''
  # Matches upstream regex: `^mkdir [/\\]tmp[/\\]wahay[/\\]...`
  + ''
    substituteInPlace hosting/service_test.go \
      --replace-fail \
        '[/\\]tmp[/\\]wahay' \
        "$TMPDIR/wahay"
  '';

  checkPhase = ''
    runHook preCheck
    make test
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    installBin bin/wahay
    installManPage packaging/ubuntu/ubuntu/usr/share/man/man1/wahay.1.gz
    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${
        lib.escapeShellArg (
          lib.makeBinPath [
            tor
            mumble
          ]
        )
      }
    )
  '';

  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Decentralized encrypted conference call application";
    homepage = "https://wahay.org/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ dvn0 ];
    mainProgram = "wahay";
  };
})
