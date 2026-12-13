{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  iana-etc,
  libredirect,
  buildGoModule,
  nodejs,
  pnpm_11,
  fetchPnpmDeps,
  pnpmConfigHook,
  esbuild,
  nix-update-script,
}:
let
  lockedEsbuild = esbuild.overrideAttrs (
    finalAttrs: prevAttrs: {
      version = "0.21.5";
      src = fetchFromGitHub {
        owner = "evanw";
        repo = "esbuild";
        tag = "v${finalAttrs.version}";
        hash = "sha256-FpvXWIlt67G8w3pBKZo/mcp57LunxDmRUaCU/Ne89B8=";
      };
      vendorHash = "sha256-+BfxCyg0KkDQpHt/wycy/8CTG6YBA/VJvJFhhzUnSiQ=";
    }
  );
in
buildGoModule (finalAttrs: {
  pname = "syncyomi";
  version = "1.9.1";

  src = fetchFromGitHub {
    owner = "SyncYomi";
    repo = "SyncYomi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-O0C420esuCqA9cLIEOtD/5YMIi34eWTTVtyfB7HxRxE=";
  };

  vendorHash = "sha256-fk7/fx4C2WC2QQtOxtEs6o7E9z1ADshY9fB8rwG2DR8=";

  subPackages = [ "." ];

  preConfigure = ''
    mkdir -p web/dist
    cp -r ${finalAttrs.passthru.web}/* web/dist
  '';

  nativeCheckInputs = lib.optionals stdenvNoCC.hostPlatform.isDarwin [ libredirect.hook ];

  preCheck = lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
    export NIX_REDIRECTS=/etc/protocols=${iana-etc}/etc/protocols:/etc/services=${iana-etc}/etc/services
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.version=v${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (!stdenvNoCC.hostPlatform.isDarwin) ''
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
        hash = "sha256-872qV5y3kz9RQo3xKkYLnryNNZ3T2Mrw44YuXnI1GIw=";
      };

      nativeBuildInputs = [
        nodejs
        pnpmConfigHook
        pnpm_11
      ];

      env.ESBUILD_BINARY_PATH = lib.getExe lockedEsbuild;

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
    homepage = "https://github.com/SyncYomi/SyncYomi";
    changelog = "https://github.com/SyncYomi/SyncYomi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      eriedaberrie
      miniharinn
    ];
    mainProgram = "syncyomi";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
