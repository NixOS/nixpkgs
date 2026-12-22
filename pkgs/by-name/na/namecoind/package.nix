{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  testers,
  python3,
  boost,
  libevent,
  db4,
  miniupnpc,
  sqlite,
  pkg-config,
  cmake,
  ninja,
  util-linux,
  hexdump,
  zeromq,
  zlib,
  darwin,
  withWallet ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "namecoind";
  version = "32.1";

  src = fetchFromGitHub {
    owner = "namecoin";
    repo = "namecoin-core";
    tag = "nc${finalAttrs.version}";
    hash = "sha256-HuW3vi5uK+WptmzKGF2WI7TnolttAhfVe1ObNQQGMEk=";
  };

  patches = [
    # Fix immediate segfault with gcc ≥ 16
    (fetchpatch {
      url = "https://github.com/namecoin/namecoin-core/commit/f5f6f326.patch";
      hash = "sha256-7ercu5Kprontg2NsUH3O63CKT5Cdqeq3xpHNoPPYJho=";
    })
  ];

  nativeBuildInputs = [
    pkg-config
    cmake
    ninja
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ util-linux ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ hexdump ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
  ];

  buildInputs = [
    boost
    libevent
    miniupnpc
    zeromq
    zlib
  ]
  ++ lib.optionals withWallet [ sqlite ]
  ++ lib.optionals (withWallet && !stdenv.hostPlatform.isDarwin) [ db4 ];

  enableParallelBuilding = true;

  cmakeFlags = [
    "-DBOOST_ROOT=${boost.out}"
    "-DBUILD_BENCH=OFF"
    "-DBUILD_TESTS=OFF"
    "-DBUILD_GUI=OFF"
    "-DENABLE_IPC=OFF"
  ]
  ++ lib.optionals (!withWallet) [
    "-DENABLE_WALLET=OFF"
  ];

  nativeCheckInputs = [ python3 ];

  doCheck = true;
  checkFlags = [ "LC_ALL=en_US.UTF-8" ];

  passthru.tests = {
    namecoin-cli = testers.testVersion {
      command = "namecoin-cli -version";
      package = finalAttrs.finalPackage;
      version = "v${finalAttrs.version}";
    };
    namecoind = testers.testVersion {
      command = "env HOME=$PWD namecoind -version";
      package = finalAttrs.finalPackage;
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    description = "Decentralized open source information registration and transfer system based on the Bitcoin cryptocurrency";
    homepage = "https://namecoin.org";
    mainProgram = "namecoin";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      lukas-sgx
      rnhmjoj
    ];
    platforms = lib.platforms.linux;
  };
})
