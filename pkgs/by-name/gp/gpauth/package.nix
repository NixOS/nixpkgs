{
  rustPlatform,
  lib,
  gpclient,
  glib-networking,
  gnutls,
  makeBinaryWrapper,
  openssl,
  pkg-config,
  perl,
  webkitgtk_4_1,
  wrapGAppsHook3,
  stdenv,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gpauth";

  # Anchor automatic updates on gpclient so the bot builds both packages.
  # nixpkgs-update: no auto update
  inherit (gpclient)
    cargoHash
    src
    version
    ;

  buildAndTestSubdir = "apps/gpauth";

  nativeBuildInputs = [
    makeBinaryWrapper
    perl
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wrapGAppsHook3
  ];
  buildInputs = [
    gnutls
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    webkitgtk_4_1
  ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # Fail in sandbox because netdev tries to read SystemConfiguration
    "--skip=cli::tests::host_id_arg_sets_profile_host_id_seed"
    "--skip=cli::tests::client_version_arg_sets_profile_client_version"
  ];

  dontWrapGApps = true;

  postFixup = ''
    wrapProgram "$out/bin/gpauth" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${lib.makeBinPath [ openssl ]}"
  '';

  passthru = {
    tests.runtime-tls = nixosTests.gpauth-tls;
  };

  meta = {
    changelog = "https://github.com/${finalAttrs.src.owner}/${finalAttrs.src.repo}/blob/${finalAttrs.src.rev}/changelog.md";
    description = "CLI for GlobalProtect VPN, based on OpenConnect, supports the SSO authentication method";
    longDescription = ''
      A CLI for GlobalProtect VPN, based on OpenConnect, supports the SSO
      authentication method. Inspired by gp-saml-gui.

      The CLI version is always free and open source in this repo. It has almost
      the same features as the GUI version.
    '';
    homepage = "https://github.com/${finalAttrs.src.owner}/${finalAttrs.src.repo}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      booxter
      m1dugh
    ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
