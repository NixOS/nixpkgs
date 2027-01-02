{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  iana-etc,
  libredirect,
  buildGoModule,
  nodejs,
  pnpm_11,
  fetchPnpmDeps,
  pnpmConfigHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "syncyomi";
  version = "1.9.2";

  src = fetchFromGitHub {
    owner = "syncyomi";
    repo = "syncyomi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I3rLJ9u0IAy1H8VzHtVwCit/FkluJa2kR3DkZB/62ys=";
  };

  vendorHash = "sha256-jvtatr8EYJF0iiR52jrfj/0BqcDiIxB+vUuAG6+gMlw=";

  excludedPackages = [
    "./e2e"
    "./internal/backup/cmd/scrub"
    "./tools/changes"
  ];

  preConfigure = ''
    mkdir -p web/dist
    cp -r ${finalAttrs.passthru.web}/* web/dist
  '';

  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isDarwin [ libredirect.hook ];

  preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
    export NIX_REDIRECTS=/etc/protocols=${iana-etc}/etc/protocols:/etc/services=${iana-etc}/etc/services
  '';

  __darwinAllowLocalNetworking = true;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=v${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    mv $out/bin/SyncYomi $out/bin/syncyomi
  '';

  passthru = {
    web = stdenvNoCC.mkDerivation (webFinalAttrs: {
      pname = "${finalAttrs.pname}-web";
      inherit (finalAttrs) src version;
      sourceRoot = "${webFinalAttrs.src.name}/web";

      pnpmDeps = fetchPnpmDeps {
        inherit (webFinalAttrs)
          pname
          version
          src
          sourceRoot
          ;
        pnpm = pnpm_11;
        fetcherVersion = 5;
        hash = "sha256-lVpNvqKcm4sYMDj7c8wROrIrhY9nu/kpgNjb2z8Ag9A=";
      };

      nativeBuildInputs = [
        nodejs
        pnpmConfigHook
        pnpm_11
      ];

      buildPhase = ''
        runHook preBuild
        pnpm build
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        cp -r dist $out
        runHook postInstall
      '';
    });

    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "web"
      ];
    };
  };

  meta = {
    description = "Open-source project to synchronize Tachiyomi manga reading progress and library across multiple devices";
    homepage = "https://github.com/syncyomi/syncyomi";
    changelog = "https://github.com/syncyomi/syncyomi/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      eriedaberrie
      miniharinn
    ];
    mainProgram = "syncyomi";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
