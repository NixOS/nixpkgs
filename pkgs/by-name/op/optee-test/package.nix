{
  fetchFromGitHub,
  isNixOS ? true,
  lib,
  nix-update-script,
  openssl,
  optee-client,
  opteeQemuAarch64,
  pkgsBuildBuild,
  stdenv,
  symlinkJoin,
  taDevKit ? opteeQemuAarch64.devkit,
}:

let
  pythonWithPackages = pkgsBuildBuild.python3.withPackages (
    p: with p; [
      cryptography
      pyelftools
    ]
  );

  opteeClientExport = symlinkJoin {
    name = "optee-client-export";
    paths = [
      optee-client
      optee-client.lib
      optee-client.dev
    ];
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "optee-test";
  version = "4.11.0";

  src = fetchFromGitHub {
    owner = "OP-TEE";
    repo = "optee_test";
    tag = finalAttrs.version;
    hash = "sha256-iAKs1jlKHWp2GJuuYtZPeJJd1coSpPfbtItWwUD5cYk=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  enableParallelBuilding = true;

  nativeBuildInputs = [ pythonWithPackages ];
  buildInputs = [
    openssl
    optee-client
  ];

  postPatch = ''
    patchShebangs .
  '';

  makeFlags = [
    "O=$(NIX_BUILD_TOP)/optee-test-out"
    "CROSS_COMPILE=${stdenv.cc.targetPrefix}"
    "OPTEE_CLIENT_EXPORT=${opteeClientExport}"
    "TA_DEV_KIT_DIR=${taDevKit}"
    "DESTDIR=$(out)"
    "TA_DIR=${if isNixOS then "/run/current-system/sw/lib/optee_armtz" else "/lib/optee_armtz"}"
    "CFG_TEE_PLUGIN_LOAD_PATH=/lib/tee-supplicant/plugins"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OP-TEE sanity test suite";
    homepage = "https://github.com/OP-TEE/optee_test";
    changelog = "https://github.com/OP-TEE/optee_test/releases/tag/${finalAttrs.version}";
    license = [
      lib.licenses.gpl2Only
      lib.licenses.bsd2
    ];
    maintainers = [
      lib.maintainers.jmbaur
      lib.maintainers.dmfrpro
    ];
    platforms = [ "aarch64-linux" ];
    mainProgram = "xtest";
  };
})
