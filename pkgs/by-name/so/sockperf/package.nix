{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  doxygen,
  versionCheckHook,
  enableTool ? false,
  enableTest ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sockperf";
  version = "3.10";

  src = fetchFromGitHub {
    owner = "Mellanox";
    repo = "sockperf";
    rev = finalAttrs.version;
    sha256 = "sha256-VvxL/bcn69uL7CBpDu4qwbKZwlC4N/kNeRX4k3UzxPI=";
  };

  nativeBuildInputs = [
    autoreconfHook
    doxygen
  ];

  # Upstream autogen.sh writes the version into build/current-version, which
  # configure.ac reads. autoreconfHook misses this, so write it ourselves.
  preAutoreconf = ''
    echo "${finalAttrs.version}" > build/current-version
  '';

  configureFlags = [
    "--enable-doc"
  ]
  ++ lib.optional enableTest "--enable-test"
  ++ lib.optional enableTool "--enable-tool";

  doCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    broken = stdenv.hostPlatform.isDarwin;
    description = "Network Benchmarking Utility";
    homepage = "https://github.com/Mellanox/sockperf";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ emilytrau ];
    platforms = lib.platforms.all;
    mainProgram = "sockperf";
  };
})
