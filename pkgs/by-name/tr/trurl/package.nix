{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  curl,
  python3,
  perl,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "trurl";
  version = "0.16.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "curl";
    repo = "trurl";
    tag = "trurl-${finalAttrs.version}";
    hash = "sha256-JzxSxHM72GaHTlTWCv1iEGNWA9F3hSd/L26vNYm1A9c=";
  };

  patches = [
    # version bump not included in the tag
    (fetchpatch {
      url = "https://github.com/curl/trurl/commit/c51fb10c9335bd6f496890e5e14abbadc19f3617.patch";
      hash = "sha256-yr8uFd0iQs5E/cDER+1BPLIsq+XjZ7xnggBfo6ESB0o=";
    })
  ];

  postPatch = ''
    patchShebangs scripts/*
  '';

  outputs = [
    "out"
    "dev"
    "man"
  ];
  separateDebugInfo = stdenv.hostPlatform.isLinux;

  enableParallelBuilding = true;

  nativeBuildInputs = [
    curl
    perl
  ];
  buildInputs = [ curl ];
  makeFlags = [ "PREFIX=$(out)" ];

  strictDeps = true;

  doCheck = true;
  nativeCheckInputs = [ python3 ];
  checkTarget = "test";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Command line tool for URL parsing and manipulation";
    homepage = "https://curl.se/trurl";
    changelog = "https://github.com/curl/trurl/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.curl;
    maintainers = with lib.maintainers; [
      christoph-heiss
      diogotcorreia
    ];
    platforms = lib.platforms.all;
    mainProgram = "trurl";
  };
})
