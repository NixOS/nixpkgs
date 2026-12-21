{
  lib,
  buildFishPlugin,
  fetchFromGitHub,
}:
buildFishPlugin (finalAttrs: {
  pname = "autopair";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "jorgebucaran";
    repo = "autopair.fish";
    tag = finalAttrs.version;
    hash = "sha256-PDqXQXv2OyUSgYeBKs9Z2ecDHVhd+wUF+AE85G02q18=";
  };

  meta = {
    description = "Auto-complete matching pairs in the Fish command line";
    homepage = "https://github.com/jorgebucaran/autopair.fish";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      figsoda
      kidonng
    ];
  };
})
