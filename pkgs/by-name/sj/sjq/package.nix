{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  simdjson,
  python3,
  jq,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sjq";
  version = "0.4.1";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "simdjson";
    repo = "sjq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-O+dKEj9sJGsAWLBL9ssFBhRcz2x6eR4o9WO3GWoXUzQ=";
  };

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    simdjson
  ];

  cmakeFlags = [
    (lib.cmakeBool "SJQ_SYSTEM_SIMDJSON" true)
  ];

  nativeCheckInputs = [
    python3
    jq
  ];
  doCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast JSON processing from the command line with simdjson";
    homepage = "https://simdjson.github.io/sjq/";
    downloadPage = "https://github.com/simdjson/sjq";
    changelog = "https://github.com/simdjson/sjq/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "sjq";
    platforms = lib.platforms.all;
  };
})
