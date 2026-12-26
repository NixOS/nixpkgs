{
  buildGoModule,
  fetchFromGitHub,
  lib,
  wirelesstools,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "ivpn";
  version = "3.17.1";

  buildInputs = [ wirelesstools ];

  src = fetchFromGitHub {
    owner = "ivpn";
    repo = "desktop-app";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XwSwh2sKs23PKP4FNkakS4DU5Ik3gp2rBXGgHJhqaRo=";
  };

  __structuredAttrs = true;

  modRoot = "cli";
  vendorHash = "sha256-BFjnK+IDB2CR17nB+i1FieE8Klj6J9waWq6LwlyyTbQ=";

  proxyVendor = true; # .c file

  ldflags = [
    "-s"
    "-w"
    "-X github.com/ivpn/desktop-app/daemon/version._version=${finalAttrs.version}"
    "-X github.com/ivpn/desktop-app/daemon/version._time=1970-01-01"
  ];

  postInstall = ''
    mv $out/bin/{cli,ivpn}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Official IVPN Desktop app";
    homepage = "https://www.ivpn.net/apps";
    changelog = "https://github.com/ivpn/desktop-app/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      kilyanni
    ];
    mainProgram = "ivpn";
  };
})
