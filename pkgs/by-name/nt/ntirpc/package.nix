{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  krb5,
  liburcu,
  libtirpc,
  libnsl,
  prometheus-cpp-lite,
  rdma-core,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ntirpc";
  version = "15.11"; # nixpkgs-update: no auto update

  src = fetchFromGitHub {
    owner = "nfs-ganesha";
    repo = "ntirpc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-CgSRianPcCuWyTY+VKMK3aQXjhBO7F7pDlY8oUAdTag=";
  };

  outputs = [
    "out"
    "dev"
  ];

  patches = [
    ./pkg-config.patch
  ];

  postPatch = ''
    substituteInPlace ntirpc/netconfig.h --replace-fail \
      "/etc/netconfig" "$out/etc/netconfig"
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    krb5
    liburcu
    libnsl
    prometheus-cpp-lite
    rdma-core
    openssl
  ];

  cmakeFlags = [
    "-DKRB5_C_CONFIG=${lib.getDev krb5}/bin/krb5-config"
    "-DUSE_MONITORING=ON"
    "-DUSE_RPC_RDMA=ON"
    "-DUSE_TLS=ON"
  ];

  postInstall = ''
    mkdir -p $out/etc

    # Library needs a netconfig to run.
    # Steal the file from libtirpc
    cp ${libtirpc}/etc/netconfig $out/etc/
  '';

  meta = {
    description = "Transport-independent RPC (TI-RPC)";
    homepage = "https://github.com/nfs-ganesha/ntirpc";
    maintainers = [ lib.maintainers.markuskowa ];
    platforms = lib.platforms.linux;
    license = lib.licenses.bsd3;
  };
})
