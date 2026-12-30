{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  udev,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "particle-cli";
  version = "3.52.6";

  src = fetchFromGitHub {
    owner = "particle-iot";
    repo = "particle-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oTFXvw7rX6zQOYeeHKhD7kBVJebGABijstBKdoBksmY=";
  };

  npmDepsHash = "sha256-VAjjg2+54O13s7tyiViZtYrY+XYfLM9g5x0l/PQncjo=";

  patches = [
    ./0001-Don-t-apply-plugdev-group-in-udev-rules.patch
  ];

  buildInputs = [
    udev
  ];

  dontNpmBuild = true;
  dontNpmPrune = false;

  postInstall = ''
    install -D -t $out/etc/udev/rules.d \
      $out/lib/node_modules/particle-cli/assets/50-particle.rules
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command Line Interface for Particle Cloud and devices";
    homepage = "https://github.com/particle-iot/particle-cli";
    maintainers = with lib.maintainers; [ jess ];
    mainProgram = "particle";
    license = lib.licenses.asl20;
  };
})
