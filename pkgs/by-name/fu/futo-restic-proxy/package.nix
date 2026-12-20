{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule (finalAttrs: {
  pname = "futo-restic-proxy";
  version = "1.35.1";

  src = fetchFromGitHub {
    owner = "futo-org";
    repo = "backups";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zfNwKIS85tZNRFIxa3rX9cDZhAv5ZL5JYQxeJdp9gnU=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/restic-proxy";

  __structuredAttrs = true;

  vendorHash = "sha256-Dulv8nGUTPN+kcNTEQNFK0AbIzR+SeF+MP+sHscOHA0=";

  env.CGO_ENABLED = "0";

  meta = {
    homepage = "https://github.com/futo-org/backups";
    changelog = "https://github.com/futo-org/backups/releases/tag/${finalAttrs.src.tag}";
    description = "FUTO Backups is a multi-tenant backup service";
    platforms = with lib.platforms; linux ++ darwin;
    license = lib.licenses.sfl;
    maintainers = with lib.maintainers; [
      tebriel
    ];
    mainProgram = "restic-proxy";
  };
})
