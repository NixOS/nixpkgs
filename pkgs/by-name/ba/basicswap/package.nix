{
  lib,
  python3Packages,
  fetchFromGitHub,
  linkFarm,
  secp256k1,
  particl-core,
  bitcoind,
  namecoind,
  monero-cli,
  wownero,
}:

let
  secp256k1_basicswap = secp256k1.overrideAttrs (old: {
    src = fetchFromGitHub {
      owner = "basicswap";
      repo = "secp256k1";
      rev = "e3b48368345594ab0417cac614ec2e8ef4c12a9f";
      hash = "sha256-RvEUMgqQTWYwrSKptT5n1JwIIS1MekKDimAVNgIGn4U=";
    };
    cmakeFlags = (old.cmakeFlags or [ ]) ++ [
      (lib.cmakeBool "SECP256K1_EXPERIMENTAL" true)
      (lib.cmakeBool "SECP256K1_ENABLE_MODULE_ED25519" true)
      (lib.cmakeBool "SECP256K1_ENABLE_MODULE_GENERATOR" true)
      (lib.cmakeBool "SECP256K1_ENABLE_MODULE_DLEAG" true)
      (lib.cmakeBool "SECP256K1_ENABLE_MODULE_ECDSAOTVES" true)
    ];
    doCheck = false;
  });
  coincurve-basicswap =
    (python3Packages.coincurve.override {
      secp256k1 = secp256k1_basicswap;
    }).overrideAttrs
      {
        version = "21.0.6";
        src = fetchFromGitHub {
          owner = "basicswap";
          repo = "coincurve";
          tag = "basicswap_v0.6";
          hash = "sha256-KaDXZhPVsv5BHBRcEQ0gcDPndpZCX2rUGzNoQmaILXg=";
        };
        patches = [ ];
      };
  bindir = linkFarm "bindir" (
    lib.mapAttrs (_: p: "${lib.getBin p}/bin") {
      particl = particl-core;
      bitcoin = bitcoind;
      namecoin = namecoind;
      monero = monero-cli;
      wownero = wownero;
    }
  );
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "basicswap";
  version = "0.19.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "basicswap";
    repo = "basicswap";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RyRgYUOg9U/A8xvuU4naSvmZMuACjiIXpgE8StvdPZQ=";
  };

  postPatch = ''
    substituteInPlace basicswap/config.py --replace-fail 'os.path.join("~", ".basicswap", "bin")' '"${bindir}"'
    substituteInPlace basicswap/bin/prepare.py \
      --replace-fail "bin_dir = None" "bin_dir = '${bindir}'" \
      --replace-fail "no_cores = False" "no_cores = True"
  '';

  build-system = with python3Packages; [
    hatchling
  ];

  dependencies = with python3Packages; [
    coincurve-basicswap
    wheel
    pyzmq
    python-gnupg
    jinja2
    pycryptodome
    pysocks
    websocket-client
  ];

  postInstall = ''
    install -Dm755 scripts/createoffers.py $out/bin/basicswap-createoffers
  '';

  doCheck = false;

  passthru.bindir = bindir;

  meta = {
    description = "Basic Atomic Swap Proof of Concept";
    homepage = "https://basicswapdex.com";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ linsui ];
    mainProgram = "basicswap-run";
  };
})
