{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "opensprinkler-card";
  version = "1.14";

  src = fetchFromGitHub {
    owner = "rianadon";
    repo = "opensprinkler-card";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SZXxr3L2OVdG4S5Ys/R0VGdn54Vh4vE7n5vG19vNJXE=";
  };

  makeCacheWritable = true;

  npmDepsHash = "sha256-Se+FXzxuQBTa3cWcyAhsY8KmeNLXAEq+ArASuR8iCSE=";

  installPhase = ''
    runHook preInstall

    mkdir $out
    install -m0644 dist/opensprinkler-card.js $out

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Home Assistant card for collecting OpenSprinkler status";
    homepage = "https://github.com/rianadon/opensprinkler-card";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jfly ];
  };
})
