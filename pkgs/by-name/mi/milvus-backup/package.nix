{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "milvus-backup";
  version = "0.6.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "zilliztech";
    repo = "milvus-backup";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BbdlGBvFYGXP6YDALWzPQkJCGxolkvdrx2fqn0Vk6Q0=";
  };

  vendorHash = "sha256-9JpCkIvJsSYOtuW+Uu4v6wHyRUS0rBYy5kTRJUi4Hp0=";

  excludedPackages = [
    "cmd/etcd-schema-verify"
    "cmd/inittarget"
  ];

  ldflags = [
    "-X github.com/zilliztech/milvus-backup/version.Version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "--help";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Backup and restore tool for Milvus";
    homepage = "https://github.com/zilliztech/milvus-backup";
    changelog = "https://github.com/zilliztech/milvus-backup/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      de11n
      despsyched
    ];
    mainProgram = "milvus-backup";
  };
})
