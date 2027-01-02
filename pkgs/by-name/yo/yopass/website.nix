{
  fetchYarnDeps,
  nodejs-slim,
  src,
  stdenv,
  version,
  yarnBuildHook,
  yarnConfigHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yopass-website";
  inherit version;

  src = src + "/website";

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/yarn.lock";
    hash = "sha256-AMvNGXOGA6yJ7XfbdLiQzNWNx+kLY+hObFmZDSIwbfE=";
  };

  nativeBuildInputs = [
    yarnConfigHook
    yarnBuildHook
    nodejs-slim
  ];

  postBuild = ''
    find dist/assets -type f \( -name '*.js' -o -name '*.css' \) -exec gzip -9kn {} +
  '';

  installPhase = ''
    runHook preInstall

    mv dist $out

    runHook postInstall
  '';
})
