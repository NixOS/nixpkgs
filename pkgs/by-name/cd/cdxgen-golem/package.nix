{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "cdxgen-golem";
  version = "4.7.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cdxgen";
    repo = "cdxgen-plugins-bin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cxm/RQzmE5bRBtAetHcckx16h82sxLdyNnRZaH2NttI=";
  };

  modRoot = "thirdparty/golem";
  vendorHash = "sha256-4Moyok5jx/F041NV6km3YithUVSVGHggBZW1/jJN7Gk=";

  subPackages = [ "cmd/golem" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  postInstall = ''
    mv $out/bin/golem $out/bin/cdxgen-golem
  '';

  # offline_test.go starts an httptest loopback server.
  __darwinAllowLocalNetworking = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Go source analysis engine emitting call graphs and data-flow slices for cdxgen and dep-scan";
    homepage = "https://github.com/cdxgen/cdxgen-plugins-bin/tree/main/thirdparty/golem";
    changelog = "https://github.com/cdxgen/cdxgen-plugins-bin/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    mainProgram = "cdxgen-golem";
  };
})
