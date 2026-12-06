{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  acl,
  libbsd,
  libyaml,
  runtimeShell,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fastrpc";
  version = "1.0.10";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "fastrpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jW8AwGBOcBpFfNKdDCoQG54sJUVGhL1j41xtklP8xj8=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libbsd
    libyaml
  ];

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace files/60-fastrpc.rules \
      --replace-fail "/bin/setfacl" "${lib.getExe' acl "setfacl"}" \
      --replace-fail "/bin/sh" "${runtimeShell}"
  '';

  preAutoreconf = ''
    mkdir -p m4
  '';

  configureFlags = [
    "--sbindir=${placeholder "out"}/bin"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "--with-udevrulesdir=${placeholder "out"}/lib/udev/rules.d"
    "--with-sysusersdir=${placeholder "out"}/lib/sysusers.d"
    "--with-config-base-dir=/run/current-system/sw/share/qcom"
  ];

  enableParallelBuilding = true;

  # The daemons and tools dlopen lib*_default_listener.so.1 and lib*dsprpc.so.1
  # from $out/lib without a direct DT_NEEDED entry, so keep $out/lib in RUNPATH.
  postFixup = ''
    for bin in adsprpcd cdsprpcd sdsprpcd gdsprpcd fastrpc_test fastrpc-healthcheck; do
      patchelf --add-rpath "$out/lib" "$out/bin/$bin"
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Qualcomm FastRPC libraries, DSP RPC daemons, and tools for Hexagon DSPs";
    homepage = "https://github.com/qualcomm/fastrpc";
    changelog = "https://github.com/qualcomm/fastrpc/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ birkskyum ];
    platforms = [ "aarch64-linux" ];
    mainProgram = "fastrpc-healthcheck";
  };
})
