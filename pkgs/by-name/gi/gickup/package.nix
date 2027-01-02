{
  lib,
  git,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "gickup";
  version = "0.10.48";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cooperspencer";
    repo = "gickup";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xIr9rRleFBcd++2AW64hmkJ+pIEKP6OBzs1EpLB6uVg=";
  };

  vendorHash = "sha256-kgXHjW1wDaueMSo3KnCn45sHp+BbVjyjmeBzoFZLTbI=";

  ldflags = [ "-X main.version=${finalAttrs.version}" ];

  nativeCheckInputs = [ git ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to backup repositories";
    homepage = "https://github.com/cooperspencer/gickup";
    changelog = "https://github.com/cooperspencer/gickup/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [ pedrosandre ];
    mainProgram = "gickup";
    license = lib.licenses.asl20;
  };
})
