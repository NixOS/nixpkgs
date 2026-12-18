{
  OVMF,
  aws-lc,
  callPackage,
  cloud-hypervisor,
  cmake,
  fetchFromGitHub,
  lib,
  nix-update-script,
  openssl,
  pkg-config,
  protobuf,
  qemu_kvm,
  rustPlatform,
  shadow,
  stdenv,
  virtiofsd,
  zstd,
  withDragonball ? true,
}:

let
  version = "4.4.0";

  kata-images-all = callPackage ./kata-images.nix { inherit version; };

  kata-images =
    kata-images-all.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  kataMakeFlags = [
    "PREFIX=${placeholder "out"}"
    "BINDIR=${placeholder "out"}/bin"
    "PKGDATADIR=${kata-images}/share/kata-containers"
    "QEMUBINDIR=${qemu_kvm}/bin"
    "CLHBINDIR=${lib.getBin cloud-hypervisor}/bin"
    # Unset upstream on aarch64, which drops the cloud-hypervisor configuration
    "CLHCMD=cloud-hypervisor"
    "DEFVIRTIOFSDAEMON=${virtiofsd}/bin/virtiofsd"
    # The openvmm package is too outdated for the OpenVMM integration
    "USE_OPENVMM=false"
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [
    # cloud-hypervisor and Dragonball refuse a firmware next to a kernel, qemu gets it back in postInstall
    "FIRMWAREPATH="
    # https://github.com/kata-containers/kata-containers/issues/13768
    "VMROOTFSDRIVER_DB=virtio-blk-mmio"
    "DEFBLOCKSTORAGEDRIVER_DB=virtio-blk-mmio"
  ]
  ++ lib.optional (!withDragonball) "USE_BUILTIN_DB=false";
in
rustPlatform.buildRustPackage {
  pname = "kata-runtime";
  inherit version;

  src = fetchFromGitHub {
    owner = "kata-containers";
    repo = "kata-containers";
    tag = version;
    hash = "sha256-62rh9yMp/VPKYpU/oEAtcWnF2Y5/c0U2GKdDah2PIHs=";
  };

  cargoHash = "sha256-zQ/Wt80CeLKmeVavGRirOgTgyVwNWekS9SaqZSkLpKI=";

  postPatch = ''
    substituteInPlace src/runtime-rs/crates/hypervisor/src/utils.rs \
      --replace-fail '&["/usr/sbin/useradd", "/sbin/useradd", "/bin/useradd"]' '&["${lib.getExe' shadow "useradd"}"]' \
      --replace-fail '&["/usr/sbin/userdel", "/sbin/userdel", "/bin/userdel"]' '&["${lib.getExe' shadow "userdel"}"]' \
      --replace-fail '&["/usr/sbin/nologin", "/sbin/nologin", "/bin/nologin"]' '&["${lib.getExe' shadow "nologin"}"]'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    openssl
    zstd
  ];

  # cmake is only used by libz-sys to build its bundled zlib-ng
  dontUseCmakeConfigure = true;

  cargoBuildFlags = [
    "-p"
    "runtime-rs"
  ];

  buildFeatures = lib.optional withDragonball "dragonball";

  # Generates crates/shim/src/config.rs and the configuration files
  preBuild = ''
    make -C src/runtime-rs static-checks-build ${lib.escapeShellArgs kataMakeFlags}
  '';

  doCheck = false;

  postInstall = ''
    make -C src/runtime-rs install-configs ${lib.escapeShellArgs kataMakeFlags}

    ln -s $out/bin/containerd-shim-kata-v2 $out/bin/containerd-shim-kata-qemu-v2
    ln -s $out/bin/containerd-shim-kata-v2 $out/bin/containerd-shim-kata-clh-v2
  ''
  + lib.optionalString stdenv.hostPlatform.isAarch64 ''
    sed -i 's!^firmware = ""!firmware = "${OVMF.fd}/FV/AAVMF_CODE.fd"!' \
      $out/share/defaults/kata-containers/runtime-rs/configuration-qemu*.toml
  '';

  passthru = {
    inherit kata-images;
    kata-images-aarch64-linux = kata-images-all.aarch64-linux;
    kata-images-x86_64-linux = kata-images-all.x86_64-linux;
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage=kata-images-aarch64-linux"
        "--subpackage=kata-images-x86_64-linux"
      ];
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Lightweight Virtual Machines like containers that provide the workload isolation and security of VMs";
    homepage = "https://github.com/kata-containers/kata-containers";
    changelog = "https://github.com/kata-containers/kata-containers/releases/tag/${version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ thomasjm ];
    mainProgram = "containerd-shim-kata-v2";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
