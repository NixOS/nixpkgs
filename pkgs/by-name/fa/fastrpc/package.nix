{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  acl,
  libbsd,
  libyaml,
  runCommandCC,
  runtimeShell,
  udevCheckHook,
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

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    udevCheckHook
  ];

  buildInputs = [
    libbsd
    libyaml
  ];

  strictDeps = true;
  __structuredAttrs = true;

  # Besides the FHS paths, escape the udev substitution characters that make
  # upstream's PROGRAM rules invalid.
  postPatch = ''
    substituteInPlace files/60-fastrpc.rules \
      --replace-fail "/bin/setfacl" "${lib.getExe' acl "setfacl"}" \
      --replace-fail "/bin/sh" "${runtimeShell}" \
      --replace-fail 'n=$' 'n=$$' \
      --replace-fail 'echo $' 'echo $$' \
      --replace-fail '%-secure' '%%-secure'

    substituteInPlace test/fastrpc_healthcheck.c \
      --replace-fail '"/lib/firmware/"' '"/run/current-system/firmware/"'
  '';

  preAutoreconf = ''
    mkdir -p m4
  '';

  configureFlags = [
    "--sbindir=${placeholder "out"}/bin"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "--with-udevrulesdir=${placeholder "out"}/lib/udev/rules.d"
    "--with-sysusersdir=${placeholder "out"}/lib/sysusers.d"
    "--with-config-base-dir=/etc/qcom"
  ];

  enableParallelBuilding = true;

  # Install the Hexagon test payloads after host ELF fixups. They have no
  # section headers and cannot be processed by patchelf.
  installFlags = [ "nobase_dist_testdsp_DATA=" ];

  postFixup = ''
    make -C test install-nobase_dist_testdspDATA

    # Daemons dlopen their listeners. The test plugins must resolve
    # libcdsprpc.so.1 themselves since RUNPATH is not inherited.
    patchelf --add-rpath "$out/lib" "$out"/bin/*dsprpcd "$out"/lib/fastrpc_test/*.so
  '';

  doInstallCheck = true;

  passthru = {
    tests.consumer =
      runCommandCC "fastrpc-consumer"
        {
          buildInputs = [ finalAttrs.finalPackage ];
          strictDeps = true;
        }
        ''
          cat > test.c <<'EOF'
          #include <fastrpc/remote.h>
          #include <fastrpc/rpcmem.h>

          int main(void) {
            // Ordinary stack memory has no DMA buffer file descriptor.
            int local;
            return rpcmem_to_fd(&local) != -1;
          }
          EOF
          for lib in adsprpc cdsprpc sdsprpc; do
            $CC test.c -l"$lib" -o test
            ${lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) "./test"}
          done
          touch "$out"
        '';
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Qualcomm FastRPC libraries, DSP RPC daemons, and tools for Hexagon DSPs";
    homepage = "https://github.com/qualcomm/fastrpc";
    changelog = "https://github.com/qualcomm/fastrpc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode # AArch64 and Hexagon test libraries
    ];
    maintainers = with lib.maintainers; [
      birkskyum
      dmfrpro
    ];
    platforms = [ "aarch64-linux" ];
    mainProgram = "fastrpc-healthcheck";
  };
})
