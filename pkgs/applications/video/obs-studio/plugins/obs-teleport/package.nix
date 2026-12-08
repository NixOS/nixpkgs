{
  buildGoModule,
  fetchFromGitHub,
  lib,
  libjpeg,
  nix-update-script,
  obs-studio,
}:

buildGoModule (finalAttrs: {
  pname = "obs-teleport";
  version = "0.8.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "fzwoch";
    repo = "obs-teleport";
    tag = finalAttrs.version;
    hash = "sha256-tGVtTVk20LqTi/dzgZUeXxTAWFh0YGho8Ch4CIfCVyM=";
  };

  vendorHash = "sha256-scc/ycMZyYhGrt9lpxVwKIGVpF8TNCtld86qHbewGEU=";

  buildInputs = [
    libjpeg
    obs-studio
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  env = {
    CGO_CFLAGS = "-I${obs-studio}/include/obs";
    CGO_LDFLAGS = "-L${obs-studio}/lib -lobs -lobs-frontend-api";
  };

  buildPhase = ''
    runHook preBuild

    go build -buildmode=c-shared -o obs-teleport.so .

    runHook postBuild
  '';

  postInstall = ''
    mkdir -p $out/lib/obs-plugins
    mv obs-teleport.so $out/lib/obs-plugins
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio plugin for an open NDI-like replacement";
    homepage = "https://github.com/fzwoch/obs-teleport";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl2Plus;
    platforms = obs-studio.meta.platforms;
  };
})
