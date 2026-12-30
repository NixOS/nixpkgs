{
  lib,
  stdenv,
  fetchFromGitHub,
  aws-lc,
  desktopToDarwinBundle,
  gtk3,
  installShellFiles,
  libGL,
  libxkbcommon,
  makeBinaryWrapper,
  nix-update-script,
  pkg-config,
  rclone,
  rustPlatform,
  sqlite,
  versionCheckHook,
  vulkan-loader,
  wrapGAppsHook3,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ludusavi";
  version = "0.32.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mtkennerly";
    repo = "ludusavi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rzhsB+0eLlhJQWgDy3kHvtfsTQFxRjuF7C/WPOHJnlI=";
  };

  # saved store path breaks after garbage collection
  postPatch = ''
    substituteInPlace src/resource/config.rs \
      --replace-fail '.map(|x| StrictPath::from(x).rendered())' '.map(|_| StrictPath::new("rclone"))'
  '';

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ desktopToDarwinBundle ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ];

  buildInputs = [
    aws-lc
    sqlite
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ gtk3 ];

  cargoHash = "sha256-PpGznsRh0w3IqC182mAb86GoEw5i1hycwn0vuMYfjHQ=";

  checkFlags = [
    "--skip=path::tests::staged_file::commit_preserves_unix_access_bits_through_symlinks"
  ];

  postInstall = ''
    install -Dm644 assets/linux/com.mtkennerly.ludusavi.metainfo.xml -t $out/share/metainfo
    install -Dm644 assets/linux/com.mtkennerly.ludusavi.desktop -t $out/share/applications
    install -Dm644 assets/icon.svg $out/share/icons/hicolor/scalable/apps/com.mtkennerly.ludusavi.svg
  ''
  # desktopToDarwinBundle upscales any PNG it finds instead of rasterizing the SVG
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 assets/icon.png $out/share/icons/hicolor/64x64/apps/com.mtkennerly.ludusavi.png
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ludusavi \
      --bash <($out/bin/ludusavi complete bash) \
      --fish <($out/bin/ludusavi complete fish) \
      --zsh <($out/bin/ludusavi complete zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  postFixup =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf $out/bin/ludusavi --add-rpath ${
        lib.makeLibraryPath [
          libGL
          libxkbcommon
          vulkan-loader
        ]
      }
    ''
    + ''
      wrapProgram $out/bin/ludusavi \
        --suffix PATH : ${lib.makeBinPath [ rclone ]} \
        "''${gappsWrapperArgs[@]}"
    '';

  dontWrapGApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Backup tool for PC game saves";
    homepage = "https://github.com/mtkennerly/ludusavi";
    changelog = "https://github.com/mtkennerly/ludusavi/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      pasqui23
      megheaiulian
      keenanweaver
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "ludusavi";
  };
})
