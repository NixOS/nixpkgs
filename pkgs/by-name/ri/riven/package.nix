{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeBinaryWrapper,
  installShellFiles,
  cacert,
  gitMinimal,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  nix-update-script,
  addDriverRunpath,
  aws-lc,
  sqlite,

  # gpui
  fontconfig,
  freetype,
  libGL,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,

  # Minecraft
  alsa-lib,
  flite,
  jdk8,
  jdk17,
  jdk21,
  jdk25,
  libjack2,
  libpulseaudio,
  libx11,
  libxcursor,
  libxext,
  libxrandr,
  libxxf86vm,
  openal,
  pipewire,
  udev,
  xrandr,

  additionalLibs ? [ ],
  additionalPrograms ? [ ],
  jdks ? [
    jdk25
    jdk21
    jdk17
    jdk8
  ],
  textToSpeechSupport ? true,
}:

let
  gameLibs = [
    (lib.getLib stdenv.cc.cc)
    openal

    ## openal
    alsa-lib
    libjack2
    libpulseaudio
    pipewire

    ## lwjgl
    libGL
    libx11
    libxcursor
    libxext
    libxrandr
    libxxf86vm
    wayland

    udev # oshi
    vulkan-loader # VulkanMod's lwjgl
  ]
  ++ lib.optional textToSpeechSupport flite
  ++ additionalLibs;

  gamePrograms = [
    xrandr # needed for LWJGL [2.9.2, 3) https://github.com/LWJGL/lwjgl/issues/128
  ]
  ++ additionalPrograms;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "riven";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "BX-Team";
    repo = "Riven";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dZI49VaRQOJYRK3fvMvsjdNtnPgShjAE4EWj/pKuOTw=";
  };

  cargoHash = "sha256-h2XBJybCO6joQ1JI8VTgZRTeoPoC4KcPdC3KbGz9sYM=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    makeBinaryWrapper
    installShellFiles
  ];

  buildInputs = [
    alsa-lib
    aws-lc
    fontconfig
    freetype
    libxcb
    libxkbcommon
    sqlite
    wayland
  ];

  nativeCheckInputs = [
    cacert
    gitMinimal
    writableTmpDirAsHomeHook
  ];
  cargoTestFlags = [ "--workspace" ];
  checkFlags = [
    # needs a non-loopback network interface, which the sandbox lacks
    "--skip=net::tests::peers_connect_over_host_candidates_and_refuse_strangers"
  ];

  postInstall = ''
    install -Dm644 assets/brand/riven.svg $out/share/icons/hicolor/scalable/apps/riven.svg
    install -Dm644 assets/brand/riven-512.png $out/share/icons/hicolor/512x512/apps/riven.png
    install -Dm644 packaging/linux/riven.desktop $out/share/applications/riven.desktop
    install -Dm644 packaging/linux/riven-mime.xml $out/share/mime/packages/riven.xml
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd riven \
      --bash <(COMPLETE=bash $out/bin/riven) \
      --zsh <(COMPLETE=zsh $out/bin/riven) \
      --fish <(COMPLETE=fish $out/bin/riven)
  '';

  # gpui dlopens the graphics and windowing libraries at runtime.
  postFixup = ''
    patchelf $out/bin/riven --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    }
    wrapProgram $out/bin/riven \
      --prefix RIVEN_JAVA_PATHS : ${lib.makeSearchPath "bin/java" jdks} \
      --prefix LD_LIBRARY_PATH : ${addDriverRunpath.driverLink}/lib:${lib.makeLibraryPath gameLibs} \
      --prefix PATH : ${lib.makeBinPath gamePrograms}
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Minecraft launcher and modpack toolkit";
    longDescription = ''
      Riven Launcher is a Minecraft launcher with its own modpack format:
      install and update packs by link, author them from the CLI.
    '';
    homepage = "https://github.com/BX-Team/Riven";
    changelog = "https://github.com/BX-Team/Riven/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # crates/riven-launch/riven-agent.jar
    ];
    maintainers = with lib.maintainers; [
      nonplay
      wiyba
    ];
    mainProgram = "riven";
    platforms = lib.platforms.linux;
  };
})
