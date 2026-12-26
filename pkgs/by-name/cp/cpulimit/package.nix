{
  lib,
  stdenv,
  fetchFromGitHub,
  procps,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cpulimit";
  version = "1.0.3";

  src = fetchFromGitHub {
    owner = "denji";
    repo = "cpulimit";
    tag = finalAttrs.version;
    hash = "sha256-6J/Gpuv4tVnyZ7xHLTKF9aQsBObH5/415fqJw6A4/ww=";
  };

  enableParallelBuilding = true;

  doCheck = true;
  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isLinux [ procps ];

  installFlags = [ "PREFIX=$(out)" ];

  meta = {
    homepage = "https://github.com/denji/cpulimit";
    changelog = "https://github.com/denji/cpulimit/releases/tag/${finalAttrs.version}";
    description = "CPU usage limiter";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl2Plus;
    mainProgram = "cpulimit";
    maintainers = [ lib.maintainers.jsoo1 ];
  };
})
