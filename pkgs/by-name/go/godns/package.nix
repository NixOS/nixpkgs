{
  lib,
  buildGoModule,
  fetchFromGitHub,
  fetchzip,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "godns";
  version = "3.4.8";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TimothyYe";
    repo = "godns";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XOV2fiG8mn/hIECGKzY58LekxaY5knC+vufZ3tqkjlg=";
  };

  vendorHash = "sha256-fYI7Mfqdl+v6+WTbnq/En4vMXlk7Tjvw1fpOSb9imAw=";

  overrideModAttrs = _: _: {
    # Keep goModules independent of passthru.web (required by nix-update --custom-dep web)
    preBuild = null;
  };

  preBuild = ''
    cp -rT ${finalAttrs.passthru.web} web/out
    go generate ./...
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  # Skip DNS lookup test that queries 8.8.8.8 over the internet
  checkFlags = [
    "-skip=^TestLookupHost_ValidServer$"
  ];

  # Go unit tests listen on and connect to localhost
  __darwinAllowLocalNetworking = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "-h";

  passthru = {
    # TODO: Build web frontend from source once nixpkgs provides a standard Bun dependency fetcher
    web = fetchzip {
      url = "https://github.com/TimothyYe/godns/releases/download/v${finalAttrs.version}/godns-web-v${finalAttrs.version}.zip";
      hash = "sha256-DohXxGshih313K4F5AS+gqszAEmNC5h07uv5sj/Hsok=";
    };

    updateScript = nix-update-script {
      extraArgs = [
        "--custom-dep"
        "web"
      ];
    };
  };

  meta = {
    description = "Self-hosted dynamic DNS (DDNS) client with multi-provider support and a built-in web panel";
    homepage = "https://github.com/TimothyYe/godns";
    changelog = "https://github.com/TimothyYe/godns/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ yinfeng ];
    mainProgram = "godns";
  };
})
