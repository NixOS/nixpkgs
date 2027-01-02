{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  rust-jemalloc-sys-unprefixed,
  sqlite,
  iproute2,
  nftables,
  shadow,
  systemd,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "geph5";
  version = "5.9.5";

  src = fetchFromGitHub {
    owner = "geph-official";
    repo = "gephgui-pkg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1Xt90lsWUNF66SNwCqe6s4N+5PK3WWA1sNq5OCW94Gc=";
    fetchSubmodules = true;
  };

  sourceRoot = "${finalAttrs.src.name}/geph5";

  cargoHash = "sha256-ja0TzjSzzalWARuDpV8RnlKXhWcPdBWMJf6AtLLvyBY=";

  postPatch = lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace binaries/geph5-app/src/platform.rs \
      --replace-fail 'run_status("systemctl"' 'run_status("${lib.getExe' systemd "systemctl"}"' \
      --replace-fail '"useradd",' '"${lib.getExe' shadow "useradd"}",' \
      --replace-fail '"/usr/sbin/nologin"' '"${shadow}/sbin/nologin"'

    substituteInPlace binaries/geph5-app/src/vpn/linux.rs \
      --replace-fail 'Command::new("nft")' 'Command::new("${lib.getExe nftables}")' \
      --replace-fail 'run("ip"' 'run("${lib.getExe' iproute2 "ip"}"'
  '';

  postInstall = ''
    rm -rf "$out/lib"
  '';

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    openssl
    rust-jemalloc-sys-unprefixed
    sqlite
  ];

  env = {
    OPENSSL_NO_VENDOR = true;
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
  };

  __darwinAllowLocalNetworking = true;

  checkFlags = [
    # Need a broker or a peer
    "--skip=china::tests::resolve_baidu_via_alidns"
    "--skip=dns::tests::resolve_google"
    "--skip=tests::test_clib"
    # Never finish
    "--skip=tests::test_blind_sign"
    "--skip=tests::test_generate_secret_key"
    "--skip=tests::live_"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=tls_certificate_matches_the_requested_name"
    "--skip=dropping_listener_owner_cancels_stack_despite_live_sender"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Modular Internet censorship circumvention system designed specifically to deal with national filtering";
    homepage = "https://geph.io";
    changelog = "https://github.com/geph-official/gephgui-pkg/releases/tag/v${finalAttrs.version}";
    mainProgram = "geph5-client";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      penalty1083
      MCSeekeri
    ];
  };
})
