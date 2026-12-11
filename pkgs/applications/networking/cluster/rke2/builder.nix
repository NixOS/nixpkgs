lib:
{
  rke2Version,
  rke2Commit,
  rke2TarballHash,
  rke2VendorHash,
  updateScript ? null,
  k8sImageTag,
  etcdVersion,
  pauseVersion,
  ccmVersion,
  dockerizedVersion,
  helmJobVersion,
  imagesVersions,
}:

# Build dependencies
{
  lib,
  stdenv,
  buildGoModule,
  go,
  makeWrapper,
  fetchzip,
  fetchurl,
  versionCheckHook,
  fetchpatch2,

  # Runtime dependencies
  procps,
  coreutils,
  util-linux,
  ethtool,
  socat,
  iptables,
<<<<<<< HEAD
<<<<<<< HEAD
  bridge-utils,
=======
<<<<<<< HEAD
  bridge-utils,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  bridge-utils,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  iproute2,
  kmod,
  lvm2,

  # Killall Script dependencies
  systemd,
  gnugrep,
  gnused,
  nftables,
  gawk,

  # Testing dependencies
  nixosTests,
}:
buildGoModule (finalAttrs: {
  __structuredAttrs = true;
  pname = "rke2";
  version = rke2Version;

  src = fetchzip {
    url = "https://github.com/rancher/rke2/archive/refs/tags/v${rke2Version}.tar.gz";
    hash = "${rke2TarballHash}";
  };

  vendorHash = rke2VendorHash;

  overrideModAttrs =
    let
      followSymlinksPatch = fetchpatch2 {
        name = "find-image-follow-symlinks.patch";
        url = "https://github.com/rorosen/wharfie/commit/a5deff0b2976625d904a084561c2ba43f3a4008a.diff";
        hash = "sha256-zSN9cz+Tpp+rAOvvxlZPB2x1cxU8s1GNlLsUsOJ5V2Y=";
      };
    in
    {
      dontFixup = false;
      fixupPhase = ''
        runHook preFixup

        patch --directory $out/github.com/rancher/wharfie -p1 < ${followSymlinksPatch}

        runHook postFixup
      '';
    };

  nativeBuildInputs = [ makeWrapper ];

  # Important utilities used by the kubelet.
  # See: https://github.com/kubernetes/kubernetes/issues/26093#issuecomment-237202494
  # Notice the list in that issue is stale, but as a redundancy reservation.
  buildInputs = [
    procps # pidof pkill
    coreutils # uname touch env nice du
    util-linux # lsblk fsck mkfs nsenter mount umount
    ethtool # ethtool
    socat # socat
    iptables # iptables iptables-restore iptables-save
<<<<<<< HEAD
<<<<<<< HEAD
    bridge-utils # brctl
=======
<<<<<<< HEAD
    bridge-utils # brctl
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    bridge-utils # brctl
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    iproute2 # ip tc
    kmod # modprobe
    lvm2 # dmsetup
  ];

  # Enable FIPS 140-3 compliance mode for Go
  # at time of writing, upstream RKE2 uses the GOEXPERIMENT BoringCrypto module instead:
  # https://docs.rke2.io/security/fips_support
  # which has been superseded by this - see https://go.dev/doc/security/fips140#goboringcrypto
  env.GOFIPS140 = "latest";
  # tlsmlkem=0 can be removed in a future version of Go, see https://github.com/golang/go/issues/75166
  env.GODEBUG = "fips140=only,tlsmlkem=0";

  # https://github.com/rancher/rke2/blob/104ddbf3de65ab5490aedff36df2332d503d90fe/scripts/build-binary#L27-L39
  ldflags =
    let
      K3S_PKG = "github.com/k3s-io/k3s";
      HELMCTR_PKG = "github.com/k3s-io/helm-controller";
      RKE2_PKG = "github.com/rancher/rke2";
    in
    [
      "-w"
      "-X ${K3S_PKG}/pkg/version.GitCommit=${lib.substring 0 6 rke2Commit}"
      "-X ${K3S_PKG}/pkg/version.Program=${finalAttrs.pname}"
      "-X ${K3S_PKG}/pkg/version.Version=v${finalAttrs.version}"
      "-X ${K3S_PKG}/pkg/version.UpstreamGolang=go${go.version}"
      "-X ${HELMCTR_PKG}/pkg/controllers/chart.DefaultJobImage=rancher/klipper-helm:${helmJobVersion}"
      "-X ${RKE2_PKG}/pkg/images.DefaultRegistry=docker.io"
      "-X ${RKE2_PKG}/pkg/images.DefaultEtcdImage=rancher/hardened-etcd:${etcdVersion}"
      "-X ${RKE2_PKG}/pkg/images.DefaultKubernetesImage=rancher/hardened-kubernetes:${k8sImageTag}"
      "-X ${RKE2_PKG}/pkg/images.DefaultPauseImage=rancher/mirrored-pause:${pauseVersion}"
      "-X ${RKE2_PKG}/pkg/images.DefaultRuntimeImage=rancher/rke2-runtime:${dockerizedVersion}"
      "-X ${RKE2_PKG}/pkg/images.DefaultCloudControllerManagerImage=rancher/rke2-cloud-provider:${ccmVersion}"
    ];

  tags = [
    "no_cri_dockerd"
    "no_embedded_executor"
    "no_stage"
    "sqlite_omit_load_extension"
    "selinux"
    "netgo"
    "osusergo"
  ];

  subPackages = [ "." ];

  installPhase = ''
    install -D $GOPATH/bin/rke2 $out/bin/rke2
    wrapProgram $out/bin/rke2 \
      --prefix PATH : ${lib.makeBinPath finalAttrs.buildInputs}

    install -D ./bundle/bin/rke2-killall.sh $out/bin/rke2-killall.sh
    wrapProgram $out/bin/rke2-killall.sh \
      --prefix PATH : ${
        lib.makeBinPath [
          systemd
          gnugrep
          gnused
          nftables
          gawk
        ]
      } \
      --prefix PATH : ${lib.makeBinPath finalAttrs.buildInputs}
  '';

  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru = {
    inherit updateScript;
    tests =
      let
        versionedPackage =
          "rke2_" + lib.replaceStrings [ "." ] [ "_" ] (lib.versions.majorMinor rke2Version);
      in
      lib.mapAttrs (name: _: nixosTests.rke2.${name}.${versionedPackage}) (
        lib.filterAttrs (n: _: n != "all") nixosTests.rke2
      );
  }
  // (lib.mapAttrs (_: value: fetchurl value) imagesVersions);

  meta = {
    homepage = "https://github.com/rancher/rke2";
    description = "Rancher's next-generation Kubernetes distribution, also known as RKE Government";
    changelog = "https://github.com/rancher/rke2/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      maevii
      rorosen
      zimbatm
      zygot
    ];
    mainProgram = "rke2";
    platforms = lib.platforms.linux;
  };
})
