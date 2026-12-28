{
  lib,
  buildGoModule,
  fetchFromGitHub,
  obs-studio,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "obs-studio-exporter";
  version = "1.0.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "lukegb";
    repo = "obs_studio_exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PDNZiYmZBGYnVW+6mKZw8H1lNv8J2WTahdC0y6lJ3fA=";
  };

  vendorHash = "sha256-r9HW4xZz7L3KtBi9ex/vGyC8rVXP97XGhJBvEqwDEYY=";

  patches = [
    ./fix-cgo-ldflags.patch
  ];

  buildInputs = [
    obs-studio
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  env.CGO_CFLAGS = "-I${obs-studio}/include/obs";

  buildPhase = ''
    runHook preBuild

    go build -buildmode=c-shared -o obs-studio-exporter.so .

    runHook postBuild
  '';

  postInstall = ''
    mkdir -p $out/lib/obs-modules/plugins
    mv obs-studio-exporter.so $out/lib/obs-modules/plugins
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Prometheus exporter for metrics from OBS Studio";
    homepage = "https://github.com/lukegb/obs_studio_exporter";
    maintainers = with lib.maintainers; [ fdeitylink ];
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
