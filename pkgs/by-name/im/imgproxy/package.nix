{
  lib,
  buildGoModule,
  fetchFromGitHub,
  pkg-config,
  vips,
  gobject-introspection,
  stdenv,
  libunwind,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "imgproxy";
  version = "4.0.27";

  src = fetchFromGitHub {
    owner = "imgproxy";
    repo = "imgproxy";
    hash = "sha256-ntusd/zzBDK/ZRBOtW15xKpe1QJAOsVEgUknIBd+77A=";
    rev = "v${finalAttrs.version}";
  };

  vendorHash = "sha256-QULisDX3GLXmSFXElg+sJ3+tHbn0PvPkXJzClf97y+8=";

  __darwinAllowLocalNetworking = true;

  nativeBuildInputs = [
    pkg-config
    gobject-introspection
  ];

  buildInputs = [ vips ] ++ lib.optionals stdenv.hostPlatform.isDarwin [ libunwind ];

  preBuild = ''
    export CGO_LDFLAGS_ALLOW='-(s|w)'
  '';

  # The test suite needs the large testdata/test-images git submodule and compares exact
  # pixel hashes that depend on the libvips build, which makes it too brittle to run here
  doCheck = false;

  postInstall = ''
    mv $out/bin/cli $out/bin/imgproxy
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast and secure on-the-fly image processing server written in Go";
    mainProgram = "imgproxy";
    homepage = "https://imgproxy.net";
    changelog = "https://github.com/imgproxy/imgproxy/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ paluh ];
  };
})
