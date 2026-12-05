{
  lib,
  stdenv,
  buildGoModule,
  cacert,
  fetchFromGitHub,
  fetchpatch,
  installShellFiles,
  nixosTests,
  externalPlugins ? [ ],
  vendorHash ? "sha256-yApPucq++OXDxLBS5PFZ2eYI2icu5Wn8kOhshB+YEgM=",
}:

let
  attrsToSources = attrs: map ({ repo, version, ... }: "${repo}@${version}") attrs;
in
buildGoModule (finalAttrs: {
  pname = "coredns";
  version = "1.15.0";

  src = fetchFromGitHub {
    owner = "coredns";
    repo = "coredns";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/r0OBNg7VlsUZkojyGT1lwca3E1ZQZ5IroVwV8y4iME=";
  };

  patches = [
    # https://github.com/coredns/coredns/pull/8769
    # Merged upstream, remove when updating to the release after 1.15.0.
    (fetchpatch {
      name = "fix-racy-port-allocation-in-view-test.patch";
      url = "https://github.com/coredns/coredns/commit/d6cd28412bcb2783e84e28c7dab4596769874ca4.patch";
      hash = "sha256-ZvFZu3Fl3dwbX4ZVv0zz7/L5/0Sh7vHE/OcwyUPm3q4=";
    })
    # https://github.com/coredns/coredns/pull/8701
    # Merged upstream, remove when updating to the release after 1.15.0.
    (fetchpatch {
      name = "skip-unavailable-secondary-loopback.patch";
      url = "https://github.com/coredns/coredns/commit/64e35cb33a9ba261e20bd1b03fa7df9bd17d57e5.patch";
      hash = "sha256-X4nrbJ9UTj5nP6sOu/HSSI9V0YYKcLJCniH0qqXU8Ko=";
    })
  ];

  inherit vendorHash;

  nativeBuildInputs = [ installShellFiles ];

  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isDarwin [ cacert ];

  outputs = [
    "out"
    "man"
  ];

  overrideModAttrs = {
    # Add plugins before vendoring the modules.
    preBuild = ''
      cp plugin.cfg plugin.cfg.orig
      ${
        (lib.concatMapStringsSep "\n" (
          plugin:
          let
            position = plugin.position or "end-of-file";
            formatPlugin = { name, repo, ... }: "${name}:${repo}";
          in
          if position == "end-of-file" then
            "echo '${formatPlugin plugin}' >> plugin.cfg"
          else if position == "start-of-file" then
            "sed -i '1i ${formatPlugin plugin}' plugin.cfg"
          else if lib.hasAttrByPath [ "before" ] position then
            ''
              if ! grep -q '^${position.before}:' plugin.cfg; then
                echo 'Failed to insert ${plugin.name} before ${position.before} in plugin.cfg: ${position.before} is not in plugin.cfg'
                exit 1
              fi
              sed -i '/^${position.before}:/i ${formatPlugin plugin}' plugin.cfg
            ''
          else if lib.hasAttrByPath [ "after" ] position then
            ''
              if ! grep -q '^${position.after}:' plugin.cfg; then
                echo 'Failed to insert ${plugin.name} after ${position.after} in plugin.cfg: ${position.after} is not in plugin.cfg'
                exit 1
              fi
              sed -i '/^${position.after}:/a ${formatPlugin plugin}' plugin.cfg
            ''
          else
            throw ''
              Unsupported position value in externalPlugin:
                ${builtins.toJSON plugin}.
              Valid values for position attr are:
                - position = "end-of-file" (the default)
                - position = "start-of-file"
                - position.before = "{other plugin}"
                - position.after = "{other plugin}"
            ''
        ) externalPlugins)
      }
      diff -u plugin.cfg.orig plugin.cfg || true
      for src in ${toString (attrsToSources externalPlugins)}; do go get $src; done
      GOFLAGS=''${GOFLAGS//-mod=vendor/} CC= GOOS= GOARCH= go generate
      go mod tidy
    '';

    # Move the modified `go.mod`, `go.sum`, and `plugin.cfg` files into the
    # vendor directory so we can retrieve them later in the `preBuild` hook.
    postBuild = ''
      mv -t vendor go.mod go.sum plugin.cfg
    '';
  };

  preBuild = ''
    chmod -R u+w vendor
    mv -t . vendor/go.{mod,sum} vendor/plugin.cfg

    CC= GOOS= GOARCH= go generate
  '';

  postPatch = ''
    substituteInPlace test/file_cname_proxy_test.go \
      --replace-fail \
        "TestZoneExternalCNAMELookupWithProxy" \
        "SkipZoneExternalCNAMELookupWithProxy"

    substituteInPlace test/readme_test.go \
      --replace-fail "TestReadme" "SkipReadme"

    substituteInPlace test/metrics_test.go \
      --replace-fail "TestMetricsRewriteRequestSize" "SkipMetricsRewriteRequestSize"

    substituteInPlace test/quic_test.go \
      --replace-fail "TestQUICReloadDoesNotPanic" "SkipQUICReloadDoesNotPanic"

    # this test fails if any external plugins were imported.
    # it's a lint rather than a test of functionality, so it's safe to disable.
    substituteInPlace test/presubmit_test.go \
      --replace-fail "TestImportOrdering" "SkipImportOrdering"

    substituteInPlace plugin/pkg/parse/transport_test.go \
      --replace-fail \
        "TestTransport" \
        "SkipTransport"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # loopback interface is lo0 on macos
    sed -E -i 's/\blo\b/lo0/' plugin/bind/setup_test.go
  '';

  preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Prevent hashicorp/go-rootcerts from invoking /usr/bin/security in the Darwin sandbox.
    export NOMAD_CACERT="$NIX_SSL_CERT_FILE"
  '';

  # The Darwin sandbox rejects UDP sendmsg from QUIC clients bound to [::] to 127.0.0.1 with EPERM.
  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "-skip=^TestServer(HTTPS3MaxConnections|QUIC_?ServeQUIC)"
  ];

  __darwinAllowLocalNetworking = true;

  postInstall = ''
    installManPage man/*
  '';

  passthru.tests = {
    coredns-external-plugins = nixosTests.coredns;
    kubernetes-single-node = nixosTests.kubernetes.dns-single-node;
    kubernetes-multi-node = nixosTests.kubernetes.dns-multi-node;
  };

  meta = {
    homepage = "https://coredns.io";
    description = "DNS server that runs middleware";
    mainProgram = "coredns";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      deltaevo
      djds
      johanot
      rtreffer
      rushmorem
    ];
  };
})
