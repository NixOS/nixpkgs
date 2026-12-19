{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nix-update-script,
  steampipe,
}:

buildGoModule rec {
  pname = "steampipe-plugin-azure";
  version = "1.19.1";

  src = fetchFromGitHub {
    owner = "turbot";
    repo = "steampipe-plugin-azure";
    tag = "v${version}";
    hash = "sha256-bI9dxrL+b7L+iwsr5NxuYvTYJRb3/QmnsotSg+Ge5AQ=";
  };

  vendorHash = "sha256-BzEKdRwQQgLC0Ai0izj5J7zS66yYv0D4YcVX2Wa9djA=";

  ldflags = [
    "-s"
    "-w"
  ];

  doCheck = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp $GOPATH/bin/steampipe-plugin-azure $out/steampipe-plugin-azure.plugin
    cp -R docs $out/.
    cp -R config $out/.

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/turbot/steampipe-plugin-azure/blob/v${version}/CHANGELOG.md";
    description = "Azure Plugin for Steampipe";
    homepage = "https://github.com/turbot/steampipe-plugin-azure";
    license = lib.licenses.asl20;
    longDescription = "Use SQL to instantly query Azure resources across regions and subscriptions.";
    maintainers = [ ];
    platforms = steampipe.meta.platforms;
  };
}
