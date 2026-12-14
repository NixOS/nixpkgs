{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  withServer ? true,
}:

buildGoModule (finalAttrs: {
  pname = "xilo";
  version = "2.0.5";

  src = fetchFromGitHub {
    owner = "stubbedev";
    repo = "xilo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TYyxdVJkHD2nEPFCkLoCAlVOB/G/x6mVFhGW1r/dD4k=";
  };

  # templui is imported only from the views `templ generate` writes, which a
  # vendor/ tree built before generation would miss.
  proxyVendor = true;
  vendorHash = "sha256-ZbMC8YXplrhJLWzgZFhVmf7HwYu4liUSqglhl1f59Is=";

  __structuredAttrs = true;

  subPackages = [ "cmd/xilo" ];

  # Client-only build without `xilo serve` and the admin UI.
  tags = lib.optionals (!withServer) [ "noserver" ];

  # The templ views are generated, not committed; templ comes from go.mod's
  # tool directive so its output matches the runtime library it pins.
  preBuild = lib.optionalString withServer ''
    go tool templ generate
  '';

  overrideModAttrs = _: { preBuild = null; };

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Self-hosted Nix binary cache with chunk-level deduplication";
    homepage = "https://github.com/stubbedev/xilo";
    changelog = "https://github.com/stubbedev/xilo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ stubbedev ];
    mainProgram = "xilo";
    platforms = lib.platforms.linux ++ lib.platforms.darwin ++ lib.platforms.freebsd;
  };
})
