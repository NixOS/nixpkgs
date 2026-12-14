{
  lib,
  buildGoModule,
  fetchFromGitHub,
  templ,
  versionCheckHook,
  nix-update-script,
  withServer ? true,
}:

buildGoModule (finalAttrs: {
  pname = "xilo";
  version = "2.0.10";

  src = fetchFromGitHub {
    owner = "stubbedev";
    repo = "xilo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-R3K/HF9l3H4EZUY0Mpro9rvNFIdWvlmourKiPpr+Shc=";
  };

  # templui is imported only from the views `templ generate` writes, which a
  # vendor/ tree built before generation would miss.
  proxyVendor = true;
  vendorHash = "sha256-o9HNzNXlwlMLJfOUJengyLJtDCJef6m/rYhZLpQ5YpM=";

  __structuredAttrs = true;

  subPackages = [ "cmd/xilo" ];

  # Client-only build without `xilo serve` and the admin UI.
  tags = lib.optionals (!withServer) [ "noserver" ];

  nativeBuildInputs = lib.optionals withServer [ templ ];

  # The templ views are generated, not committed.
  preBuild = lib.optionalString withServer ''
    templ generate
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
