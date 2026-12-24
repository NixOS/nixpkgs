{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "age-keylookup";
  version = "0.11.0";

  src = fetchFromGitHub {
    owner = "FiloSottile";
    repo = "torchwood";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6rhEmNSekAFkp9SMeVBFdK2kFhd4ql3lrXJLJjTnh5Q=";
  };

  subPackages = [ "cmd/age-keylookup" ];

  vendorHash = "sha256-GDi5ojs166WFP56rxUOAlfXN3zk/lqWfnf2y+irmcIw=";

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;
  strictDeps = true;

  meta = {
    homepage = "https://github.com/FiloSottile/torchwood";
    description = "Tool to look up age public keys from a keyserver";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ rixxc ];
    platforms = lib.platforms.all;
  };
})
