{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  buildGoModule,
  aws-lc,
  dbus,
  libmnl,
  libnftnl,
  pkg-config,
  protobuf,
  sqlite,
  zstd,
  versionCheckHook,
  nix-update-script,
  nixosTests,
  _experimental-update-script-combinators,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nym-vpnd";
  version = "2026.18.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nymtech";
    repo = "nym-vpn-client";
    tag = "nym-vpn-v${finalAttrs.version}";
    hash = "sha256-48GgTfloXtNTOOVMqeB5l9MljssQs0QaAF5VrCDyfDI=";
  };

  cargoRoot = "nym-vpn-core";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoHash = "sha256-7MwNBA7quJOyglAsVNtN7/Q8p2Q5S2Okn3mi0/RmiOI=";

  # This build script syncs a file of the nym workspace, which is not part of
  # the vendored crate.
  postPatch = ''
    echo 'fn main() {}' > "$cargoDepsCopy"/source-git-*/nym-network-defaults-*/build.rs
  '';

  cargoBuildFlags = [
    "--package=nym-vpnd"
    "--package=nym-exclude"
    "--package=nym-socks5-proxy"
  ];

  # There is no git repository to read these from.
  env = {
    VERGEN_GIT_BRANCH = "HEAD";
    VERGEN_GIT_COMMIT_TIMESTAMP = "1970-01-01T00:00:00Z";
    VERGEN_GIT_SHA = finalAttrs.src.tag;
  };

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    dbus
    libmnl
    libnftnl
    sqlite
    zstd
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # The nym-wg-go crate links the wireguard-go static library from
  # $BUILD_TOP/build/lib/<rust target>.
  preBuild = ''
    export BUILD_TOP="$NIX_BUILD_TOP/libwg"
    mkdir -p "$BUILD_TOP/build/lib/${stdenv.hostPlatform.rust.rustcTarget}"
    ln -s ${finalAttrs.passthru.libwg}/lib/libwg.a \
      "$BUILD_TOP/build/lib/${stdenv.hostPlatform.rust.rustcTarget}/libwg.a"
  '';

  # The test suite needs network access.
  doCheck = false;

  # The daemon tries to write this policy to /usr/share at startup unless
  # polkit already knows the action.
  postInstall = ''
    install -Dm644 nym-vpn-core/crates/nym-ipc/.pkg/com.nymvpn.vpnd.unix-access.policy \
      -t $out/share/polkit-1/actions
  '';

  passthru = {
    libwg = buildGoModule {
      pname = "nym-vpn-libwg";
      inherit (finalAttrs) version src;

      modRoot = "wireguard/libwg";
      vendorHash = "sha256-06vAieHlWmePKMsjQIlUcxX2riZJSHaNa1AD/oXaFwM=";

      env.CGO_ENABLED = 1;

      buildPhase = ''
        runHook preBuild
        go build -ldflags=-buildid= -trimpath -buildvcs=false \
          -buildmode=c-archive -o $out/lib/libwg.a .
        runHook postBuild
      '';

      dontInstall = true;
      doCheck = false;

      meta = {
        description = "Wireguard-go static library used by nym-vpnd";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };

    tests = {
      inherit (nixosTests) nym-vpn;
    };

    # nym-vpn-app shares the source of this package but has its own hashes.
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script {
        extraArgs = [
          "--version-regex=^nym-vpn-v(\\d+\\.\\d+\\.\\d+)$"
          "--subpackage=libwg"
        ];
      })
      (nix-update-script {
        attrPath = "nym-vpn-app";
        extraArgs = [ "--version=skip" ];
      })
    ];
  };

  meta = {
    description = "Daemon of NymVPN, a VPN client for the Nym mixnet";
    homepage = "https://nymvpn.com";
    changelog = "https://github.com/nymtech/nym-vpn-client/releases/tag/nym-vpn-v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ rachyandco ];
    mainProgram = "nym-vpnd";
    platforms = lib.platforms.linux;
  };
})
