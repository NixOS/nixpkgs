{
  lib,
  fetchFromGitHub,
  fetchurl,
  rustPlatform,
  buildGoModule,
  linkFarm,
  cacert,
  git,
  versionCheckHook,
  pkg-config,
  aws-lc,
  zstd,
  go,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "llmman";
  version = "0.1.890";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "llmmanorg";
    repo = "llmman";
    tag = "v${finalAttrs.version}";
    hash = "sha256-R4jh+C0urh9+NXEv8+X9eXcV8SzGA2aO8Mxoo9mhjiQ=";
  };

  cargoHash = "sha256-VlsmBixTYwik1kWWHaASDkya3X4sQxgRBVeiR0qmXYk=";

  goModules =
    (buildGoModule {
      pname = "${finalAttrs.pname}-go-shim";
      inherit (finalAttrs) version src;
      modRoot = "go-shim";
      vendorHash = "sha256-1hm4/arA5Z8/PEz3qv7d0FiEwA3Q6XmKbNCpa79uUZs=";
    }).goModules;

  # Pinned in build.rs's FETCHED_ASSETS
  manateePng = fetchurl {
    url = "https://github.com/llmmanorg/llmman/releases/download/docs-assets/llmman-mark.png";
    hash = "sha256-xgNnEaNJ3I+LK0QFvpCzQrR3289KfZXrfQW0JwKiQdU=";
  };

  webuiFetched = linkFarm "llmman-webui-fetched" {
    "manatee.png" = finalAttrs.manateePng;
  };

  postPatch = ''
    substituteInPlace build.rs \
      --replace-fail 'out_dir.join("webui_fetched")' 'PathBuf::from("${finalAttrs.webuiFetched}")'

    # The fake ssh scripts reset PATH to /usr/bin:/bin, which lacks
    # mktemp/mkfifo in the sandbox; keep the inherited PATH instead.
    substituteInPlace tests/ssh.rs \
      --replace-fail '$FAKE_SSH_BIN:/usr/bin:/bin' '$FAKE_SSH_BIN:$PATH'

    # Likewise, the fake docker script can't find sleep in /usr/bin:/bin.
    substituteInPlace tests/cli.rs \
      --replace-fail 'pull) sleep 600' "pull) $(type -P sleep) 600"
  '';

  nativeBuildInputs = [
    pkg-config
    go
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  cargoBuildFlags = [
    "--bin=llmman"
  ];

  env = {
    LLMMAN_GIT_DESCRIBE = "890802b";
    GOFLAGS = "-mod=vendor -trimpath";
    GOPROXY = "off";
    GOTOOLCHAIN = "local";
  };

  preBuild = ''
    # Do this here instead of postPatch to make sure cargoSetupHook has
    # already compared Cargo.lock against the vendored copy.
    substituteInPlace Cargo.toml \
      --replace-fail 'version = "0.1.0"' 'version = "${finalAttrs.version}"'
    substituteInPlace Cargo.lock \
      --replace-fail $'name = "llmman"\nversion = "0.1.0"' $'name = "llmman"\nversion = "${finalAttrs.version}"'

    export GOCACHE=$TMPDIR/go-cache
    export GOPATH=$TMPDIR/go
    cp -r --no-preserve=mode ${finalAttrs.goModules} go-shim/vendor
  '';

  nativeCheckInputs = [
    cacert
    git
  ];

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  checkFlags = [
    # require network access
    "--skip=hf::download::tests::head_metadata_reads_the_intermediate_hop_not_the_final_cdn_response"
    "--skip=xet_fetch::tests::download_writes_and_hashes_a_real_small_xet_backed_file_and_reports_its_size"
    "--skip=xet_fetch::tests::stream_to_writer_downloads_a_real_small_xet_backed_file"
    "--skip=xet_fetch::tests::stream_to_writer_rejects_an_invalid_hash_cleanly"
    # pulls a model from docker.io
    "--skip=launch_qwen_with_model"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Run any agent on any model, models stored as OCI images";
    homepage = "https://llmmanorg.github.io/";
    changelog = "https://github.com/llmmanorg/llmman/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "llmman";
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
