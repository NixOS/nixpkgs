{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  autoPatchelfHook,
  makeWrapper,
  stdenv,
  alsa-lib,
  fontconfig,
  libxkbcommon,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  dbus,
  wl-clipboard,
  xclip,
  xdg-utils,
  nix-update-script,
  proxy ? null,
}:
let
  proxyFlags = lib.optionalString (proxy != null) (
    lib.concatMapStringsSep " " (var: "--set-default ${var} ${lib.escapeShellArg proxy}") [
      "HTTP_PROXY"
      "HTTPS_PROXY"
    ]
  );
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "neuro-karaoke-wrapper";
  version = "1.9.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "AferilVT";
    repo = "neuro-karaoke-wrapper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1TRDmykNBmp+zyf/pZa65TfqzItjnFQOheyw4Ukg+bc=";
  };

  sourceRoot = "${finalAttrs.src.name}/Desktop";

  cargoHash = "sha256-bGhTcl5rjmSnpDPGEu3xVbbVWw29SVCl/O2g+CCueNc=";
  cargoBuildFlags = [
    "-p"
    "nk-app"
  ];
  doCheck = false;

  nativeBuildInputs = [
    pkg-config
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    fontconfig
    stdenv.cc.cc.lib
  ];

  runtimeDependencies = [
    fontconfig
    libxkbcommon
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
    dbus
  ];

  postInstall = ''
    install -Dm644 packaging/linux/neurokaraoke.desktop \
      $out/share/applications/neurokaraoke.desktop
    substituteInPlace $out/share/applications/neurokaraoke.desktop \
      --replace-fail "Exec=/usr/bin/neurokaraoke" "Exec=neurokaraoke"
    install -Dm644 crates/nk-app/assets/icon-256.png \
      $out/share/icons/hicolor/256x256/apps/neurokaraoke.png
  '';

  postFixup = ''
    wrapProgram $out/bin/neurokaraoke \
      --suffix PATH : ${
        lib.makeBinPath [
          wl-clipboard
          xclip
          xdg-utils
        ]
      } \
    ${proxyFlags}
    ln -s neurokaraoke $out/bin/neuro-karaoke-wrapper
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Desktop player for neurokaraoke.com";
    homepage = "https://neurokaraoke.com";
    license = lib.licenses.gpl3Only;
    mainProgram = "neurokaraoke";
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.semka612 ];
  };
})
