{
  lib,
  callPackage,
  dbus,
  fetchFromGitHub,
  lcms2,
  libdisplay-info,
  libgbm,
  libglvnd,
  libinput,
  librusty_v8 ? callPackage ./librusty_v8.nix { },
  libxcb,
  libxcb-cursor,
  libxkbcommon,
  makeBinaryWrapper,
  nix-update-script,
  pipewire,
  pixman,
  pkg-config,
  rustPlatform,
  seatd,
  systemdLibs,
  versionCheckHook,
  wayland,
  xwayland,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "shojiwm";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "bea4dev";
    repo = "ShojiWM";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IPug8Ha/62VT8v+AuqvQ0rR41eiv1QRvvPUn0mLA8V8=";
  };

  cargoHash = "sha256-vnOAjobCdwbaRKc+PXZVUU1JRUzZxrwgV9KrIVOJ6zI=";

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    # An update of ShojiWM can need another librusty_v8
    if ! grep -A1 '^name = "v8"$' Cargo.lock | grep -qF '"${librusty_v8.version}"'; then
      echo "librusty_v8.nix does not match the v8 crate in Cargo.lock" >&2
      exit 1
    fi

    substituteInPlace src/shojiwm/src/paths.rs \
      --replace-fail /usr/lib/shojiwm "$out/lib/shojiwm"
    substituteInPlace dist/{shojiwm-session,*.desktop,*.service} \
      --replace-fail /usr/bin "$out/bin"
  '';

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    lcms2
    libdisplay-info
    libgbm
    libinput
    libxcb
    libxcb-cursor
    libxkbcommon
    pipewire
    pixman
    seatd
    systemdLibs # For libudev
    wayland
  ];

  env.RUSTY_V8_ARCHIVE = librusty_v8;

  cargoBuildFlags = [
    # Not the test tools of the portal
    "--bin=shoji_wm"
    "--bin=xdg-desktop-portal-shojiwm"
  ];

  # The rendering tests need an EGL driver, which the sandbox does not have
  doCheck = false;

  postInstall = ''
    mkdir -p $out/lib/shojiwm/{packages,tools} $out/share/shojiwm
    cp -r packages/shoji_wm $out/lib/shojiwm/packages/
    cp tools/decoration-runtime.ts $out/lib/shojiwm/tools/
    # Copied to ~/.config/shojiwm on the first start
    cp -r packages/config $out/share/shojiwm/default-config

    install -Dm755 dist/shojiwm-session -t $out/bin
    install -Dm644 dist/shojiwm.desktop -t $out/share/wayland-sessions
    install -Dm644 dist/shojiwm.portal -t $out/share/xdg-desktop-portal/portals
    install -Dm644 dist/shojiwm-portals.conf -t $out/share/xdg-desktop-portal
    install -Dm644 dist/org.freedesktop.impl.portal.desktop.shojiwm.service -t $out/share/dbus-1/services
    install -Dm644 dist/xdg-desktop-portal-shojiwm.service -t $out/share/systemd/user
  '';

  postFixup = ''
    # These libraries are loaded with dlopen()
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libglvnd
        libxkbcommon
        wayland
      ]
    } $out/bin/{shoji_wm,xdg-desktop-portal-shojiwm}

    wrapProgram $out/bin/shoji_wm \
      --suffix PATH : ${
        lib.makeBinPath [
          dbus # For dbus-update-activation-environment
          xwayland
        ]
      }
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    providedSessions = [ "shojiwm" ];
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Wayland compositor scripted in TypeScript";
    homepage = "https://github.com/bea4dev/ShojiWM";
    changelog = "https://github.com/bea4dev/ShojiWM/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.AND [
      lib.licenses.mit
      lib.licenses.mpl20 # The built-in xwayland-satellite
    ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode # librusty_v8
    ];
    maintainers = with lib.maintainers; [ bea4dev ];
    mainProgram = "shoji_wm";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
