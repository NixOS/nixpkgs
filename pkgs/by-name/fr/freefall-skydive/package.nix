{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  nasm,
  pkg-config,
  libGL,
  libgbm,
  libopus,
  libxcb,
  libxkbcommon,
  pipewire,
  libx11,
  libxcursor,
  libxi,
  libxrender,
  wayland,
  espeak-ng,
  fuzzel,
  grim,
  pulseaudio,
  wtype,
  xdg-utils,
  dejavu_fonts,
  makeFontsConf,
  xvfb-run,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "freefall-skydive";
  version = "0.18.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "colonelpanic8";
    repo = "freefall";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WuNC0vJRSil9mcq++73bFCrtA7gwf9q1TCfqXByaq7Q=";
  };

  cargoHash = "sha256-gFKooyt3LR5PZFNBgJsNy8NgB+g8x4a87eX2d0zp4XU=";

  nativeBuildInputs = [
    makeBinaryWrapper
    nasm
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    libGL
    libgbm
    libopus
    libxcb
    libxkbcommon
    pipewire
  ];

  nativeCheckInputs = [ xvfb-run ];

  preCheck = ''
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}
    export LD_LIBRARY_PATH=${lib.makeLibraryPath [ wayland ]}
  '';

  postInstall = ''
    install -Dm644 packaging/freefall.desktop -t $out/share/applications
    install -Dm644 packaging/freefall.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 packaging/freefall.png -t $out/share/icons/hicolor/256x256/apps
    install -Dm644 packaging/io.github.colonelpanic8.freefall.appdata.xml -t $out/share/metainfo
    install -Dm644 LICENSE src/brand/inter/Inter-LICENSE.txt -t $out/share/licenses/${finalAttrs.pname}
  '';

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [ wayland ]} $out/bin/freefall-wayland
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        libx11
        libxcursor
        libxi
        libxrender
        wayland
      ]
    } $out/bin/${finalAttrs.meta.mainProgram}

    wrapProgram $out/bin/${finalAttrs.meta.mainProgram} \
      --suffix PATH : ${
        lib.makeBinPath [
          espeak-ng
          fuzzel
          grim
          pulseaudio
          wtype
          xdg-utils
        ]
      }
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Unofficial desktop client for OpenAI Skydive";
    homepage = "https://github.com/colonelpanic8/freefall";
    changelog = "https://github.com/colonelpanic8/freefall/releases/tag/v${finalAttrs.version}";
    license = [
      lib.licenses.mit
      lib.licenses.ofl
    ];
    maintainers = [ lib.maintainers.imalison ];
    mainProgram = "freefall";
    platforms = lib.platforms.linux;
  };
})
