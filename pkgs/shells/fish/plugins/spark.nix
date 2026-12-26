{
  lib,
  buildFishPlugin,
  fetchFromGitHub,
}:
let
  self = buildFishPlugin {
    pname = "spark";
    version = "2.0.0";

    src = fetchFromGitHub {
      owner = "jorgebucaran";
      repo = "spark.fish";
      tag = self.version;
      hash = "sha256-cdrpXWgMn3ZuDsBxdbJPQIjUtA6i8DK3nziqHW484gA=";
    };

    meta = {
      description = "Sparklines for Fish";
      homepage = "https://github.com/jorgebucaran/spark.fish";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [ theobori ];
    };
  };
in
self
