{
  lib,
  buildGo127Module,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

let
  version = "2.9.2";

  src = fetchFromGitHub {
    owner = "maximhq";
    repo = "bifrost";
    tag = "transports/v${version}";
    hash = "sha256-Z9rw68VcCFmqmyG9ibBB/KMTEaTtu0vIMSiVnbKhhUI=";
  };

  ui = buildNpmPackage {
    pname = "bifrost-ui";
    inherit version src;
    sourceRoot = "${src.name}/ui";

    npmDepsHash = "sha256-dchF87p7YyNYNWuqb1E/fyVdjQy3q8Glj60UctcXKY4=";

    # The default `build` script also copies its output into the Go tree, which
    # lies outside this source root; `build-enterprise` only runs the build.
    npmBuildScript = "build-enterprise";

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/ui"
      cp -R --no-preserve=all out/. "$out/ui/"
      runHook postInstall
    '';
  };
in
buildGo127Module (finalAttrs: {
  pname = "bifrost";
  inherit version src;

  __structuredAttrs = true;

  modRoot = "transports";
  subPackages = [ "bifrost-http" ];
  vendorHash = "sha256-zBXEX5Eo8LdmHGG9oyMvmCjcfh2/JpSuydsSSavZe0I=";

  doCheck = false;

  overrideModAttrs = _: _: {
    # Keep UI out of module fetch dependencies
    preBuild = "";
  };

  # Provide the pre-built UI for //go:embed all:ui inside bifrost-http.
  preBuild = ''
    rm -rf bifrost-http/ui
    mkdir -p bifrost-http/ui
    cp -R --no-preserve=all ${ui}/ui/. bifrost-http/ui/
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=v${version}"
  ];

  passthru = {
    inherit ui;
    tests = { inherit (nixosTests) bifrost; };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "ui"
      ];
    };
  };

  meta = {
    description = "High-performance LLM gateway with native MCP support";
    longDescription = ''
      Bifrost is an OpenAI-compatible HTTP gateway that unifies access to 15+
      LLM providers, exposes Model Context Protocol (MCP) servers behind a
      single endpoint, and adds semantic caching, automatic failover and
      weighted key selection.
    '';
    homepage = "https://github.com/maximhq/bifrost";
    changelog = "https://github.com/maximhq/bifrost/releases/tag/transports/v${version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ManUtopiK ];
    mainProgram = "bifrost-http";
    platforms = lib.platforms.linux;
  };
})
