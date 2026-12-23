{
  lib,
  buildGo127Module,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

let
  version = "2.8.0";

  src = fetchFromGitHub {
    owner = "maximhq";
    repo = "bifrost";
    tag = "transports/v${version}";
    hash = "sha256-Gse5xgnkLjdq6Vsrl3bkEOmRDS3ud9JpqVRnkk+NDDU=";
  };

  ui = buildNpmPackage {
    pname = "bifrost-ui";
    inherit version src;
    sourceRoot = "${src.name}/ui";

    npmDepsHash = "sha256-JtaSXBfz7toZ8gF9Jjq5iveV/b5obQNhA9VvjyvDky0=";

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
  vendorHash = "sha256-R14F3EEz1YMZy/DEH/oQIFsM9HTKyixCBmtPDwA3FWM=";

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
