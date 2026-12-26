{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
}:

buildGo127Module (finalAttrs: {
  pname = "go-avahi-cname";
  version = "3.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "grishy";
    repo = "go-avahi-cname";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JsIpLwZtSUp+N5CROiQo0VOTBnTuzlYmCPmhG1ikzHs=";
  };

  vendorHash = "sha256-25mTJ8LJcvB/tA3kYM9TGufshBiAi2YnN/eRZRrGnSk=";

  ldflags = [
    "-w"
    "-s"
    "-X=main.version=${finalAttrs.version}"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lightweight mDNS publisher of subdomains for your machine";
    homepage = "https://github.com/grishy/go-avahi-cname";
    changelog = "https://github.com/grishy/go-avahi-cname/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      grishy
      sarahec
    ];
    mainProgram = "go-avahi-cname";
  };
})
