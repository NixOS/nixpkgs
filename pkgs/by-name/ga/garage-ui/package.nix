{
  lib,
  buildGoModule,
  buildNpmPackage,
  fetchFromGitHub,
  go-swag,
  makeBinaryWrapper,
  nix-update-script,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "garage-ui";
  version = "0.14.0";

  src = fetchFromGitHub {
    owner = "Noooste";
    repo = "garage-ui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XlzNHTSHr8jJUPHmbyxy71hbjHt46fLPk8n8J0oAfLc=";
  };

  frontend = buildNpmPackage {
    pname = "garage-ui-frontend";
    inherit (finalAttrs) version src;
    sourceRoot = "${finalAttrs.src.name}/frontend";

    npmDepsHash = "sha256-5WCijC0b8iXKupE/6n9CqWtD+sfK4pgi4MnOOI1XqJA=";

    strictDeps = true;
    __structuredAttrs = true;

    installPhase = ''
      runHook preInstall
      cp -r dist $out
      runHook postInstall
    '';
  };

  strictDeps = true;
  __structuredAttrs = true;

  modRoot = "backend";
  vendorHash = "sha256-HSDpfmNbV0a2hNC0TytrzcDjJZpnUFbSZ1mtnt60JRw=";

  excludedPackages = [
    # Fills a development cluster with sample data.
    "cmd/seed"
    # Needs Docker Compose and a running Garage (build tag `smoke`).
    "tests/smoke"
  ];

  nativeBuildInputs = [
    go-swag
    makeBinaryWrapper
  ];

  # The Swagger docs package is generated, not checked in.
  postConfigure = ''
    swag init
  '';

  # The tests start local HTTP servers.
  __darwinAllowLocalNetworking = true;

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  # No versionCheckHook: the binary has no --version flag. The upstream request
  # was closed without adding one: https://github.com/Noooste/garage-ui/issues/146

  # The server looks for the frontend in ./frontend/dist, relative to the working directory.
  # GARAGE_UI_SERVER_FRONTEND_PATH points it at the store instead. The variable takes
  # precedence over `server.frontend_path` from a config file, so set the variable (not the
  # config key) to use another frontend. The wrapper can go once upstream finds the frontend
  # next to the binary; the request was closed without that change:
  # https://github.com/Noooste/garage-ui/issues/145
  postInstall = ''
    mkdir -p $out/share
    cp -r ${finalAttrs.frontend} $out/share/garage-ui
    wrapProgram $out/bin/garage-ui \
      --set-default GARAGE_UI_SERVER_FRONTEND_PATH $out/share/garage-ui
  '';

  passthru = {
    tests = { inherit (nixosTests) garage-ui; };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "frontend"
      ];
    };
  };

  meta = {
    description = "Web interface for managing Garage object storage clusters";
    homepage = "https://github.com/Noooste/garage-ui";
    changelog = "https://github.com/Noooste/garage-ui/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      mit
      # The bundled Geist fonts
      ofl
    ];
    maintainers = with lib.maintainers; [ tioan ];
    platforms = lib.platforms.unix;
    mainProgram = "garage-ui";
  };
})
