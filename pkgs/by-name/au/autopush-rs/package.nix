{
  lib,
  pkgs,
  nixosTests,
  fetchFromGitHub,
  rustPlatform,
  stdenv,
  pkg-config,
  cmake,
  aws-lc,
  zstd,
  openssl,
  libffi,
  grpc,
  nix-update-script,
  python3Packages,
}:
let
  #script to generate the fernet key
  fernetKey =
    {
      src,
      version,
    }:
    python3Packages.buildPythonApplication {
      pname = "fernet_key";
      inherit version src;

      format = "other";

      # custom installPhase doesn't install .dist-info/METADATA
      dontCheckPythonMetadata = true;

      # this would run the upstream docker makefile
      dontBuild = true;

      dependencies = [ python3Packages.cryptography ];

      installPhase = ''
        mkdir -p $out/bin
        echo "#!/usr/bin/env python3" |  \
        cat - $src/scripts/fernet_key.py > $out/bin/fernet_key
        chmod +x $out/bin/fernet_key
      '';

      postFixup = ''
        wrapPythonPrograms
      '';
    };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "autopush";
  version = "1.86.0";

  __structuredAttrs = true;

  outputs = [
    "out"
    "fernet"
  ];

  src = fetchFromGitHub {
    owner = "mozilla-services";
    repo = "autopush-rs";
    tag = finalAttrs.version;
    hash = "sha256-7qK+pkW6/L5WaOln1EGgkIadHUfVU58As0PXMX8bMZQ=";
  };

  patches = [ ./0001-delete-acked-messages.patch ]; # See https://github.com/mozilla-services/autopush-rs/pull/1234

  cargoHash = "sha256-UAdDTy2zHJHFreqKp0njt/3Pml4K1ZFlhhi5SI4dHh8=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    cmake
  ];

  buildInputs = [
    aws-lc
    zstd
    openssl
    libffi
    grpc
  ];

  # by default only google bigtable is supported as a db
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "enterprise"
  ];

  env = {
    #needed for bingen to find libc
    BINDGEN_EXTRA_CLANG_ARGS = "-I${stdenv.cc.libc.dev}/include";
    CMAKE_POLICY_VERSION_MINIMUM = "3.5";
  };

  #check build fails
  doCheck = false;

  postInstall = ''
    mkdir -p $fernet/bin
    ln -s ${fernetKey { inherit (finalAttrs) src version; }}/bin/fernet_key $fernet/bin/fernet_key
  '';

  passthru = {
    tests = nixosTests.autopush-rs;
    services.autoconnect = {
      imports = [
        (lib.modules.importApply ./service-autoconnect.nix { inherit pkgs; })
      ];
      autoconnect.package = finalAttrs.finalPackage;
    };
    services.autoendpoint = {
      imports = [
        (lib.modules.importApply ./service-autoendpoint.nix { inherit pkgs; })
      ];
      autoendpoint.package = finalAttrs.finalPackage;
    };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Mozilla Push server and Push Endpoint";
    homepage = "https://mozilla-services.github.io/autopush-rs/index.html";
    changelog = "https://github.com/mozilla-services/autopush-rs/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mpl20;
    platforms = lib.platforms.linux;
    maintainers = [
      lib.maintainers.zimward
    ];
    # install the fernet_key script in devshells as users will only use it once most likely
    outputsToInstall = [
      "out"
      "fernet"
    ];
  };
})
