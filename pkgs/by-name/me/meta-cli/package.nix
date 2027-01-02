{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
  gitMinimal,
  procps,
  util-linuxMinimal,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "meta-cli";
  version = "0.4.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "gitkb";
    repo = "meta";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zyTKsM0z6cbyXXddhUU9j/aI5k62rORL6QAvPFPJ4RM=";
  };

  cargoHash = "sha256-f8IPjQ/KwXsae6nnVV8krGY1qfgC82nNo4KPaa9FCPs=";

  postPatch = ''
    # The CLI embeds the build time in its version output.
    substituteInPlace meta_cli/build.rs \
      --replace-fail 'chrono::Utc::now()' "chrono::DateTime::from_timestamp($SOURCE_DATE_EPOCH, 0).unwrap()"

    # The test sandboxes reset PATH to FHS directories.
    substituteInPlace meta_cli/{src,tests}/*.rs \
      --replace-quiet /usr/bin:/bin "$PATH" \
      --replace-quiet /usr/bin/touch "$(command -v touch)"
  '';

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ zstd ];

  nativeCheckInputs = [
    gitMinimal
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    procps
    util-linuxMinimal
  ];

  # Requires the upstream Git index.
  checkFlags = [ "--skip=every_fact_has_one_source_in_each_enabled_group" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Manage multiple Git repositories as a single workspace";
    homepage = "https://github.com/gitkb/meta";
    changelog = "https://github.com/gitkb/meta/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "meta";
    maintainers = [ lib.maintainers.markwellis ];
  };
})
