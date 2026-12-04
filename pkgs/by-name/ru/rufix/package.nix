{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  versionCheckHook,
  pkg-config,
  cmake,
  wayland-protocols,
  wayland,
  libxkbcommon,
  libxcb,
  libx11,
  vulkan-loader,
  fontconfig,
  freetype,
  openssl,
  zstd,
  alsa-lib,
  glib,
  cdrtools,
  p7zip,
  wimlib,
  dosfstools,
  util-linux,
  parted,
  systemd,
  ntfs3g,
  exfatprogs,
  e2fsprogs,
  udftools,
  curl,
  makeWrapper,
  ms-sys,
  syslinux,
  grub2,
}:

let
  guiLibs = [
    wayland
    libxkbcommon
    libxcb
    libx11
    vulkan-loader
    fontconfig
    freetype
    openssl
    zstd
    alsa-lib
    glib
  ];
  runtimeTools = [
    util-linux
    parted
    systemd
    dosfstools
    ntfs3g
    exfatprogs
    e2fsprogs
    udftools
    p7zip
    cdrtools
    wimlib
    curl
    ms-sys
    syslinux
    grub2
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rufix";
  version = "0.2.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "LarpEnterprises";
    repo = "rufix";
    rev = "v${finalAttrs.version}";
    hash = "sha256-H49jFvA9/faK45AGhbvKwDlkzHoLp/Aoc6YnR7Yr8SE=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  # The GUI is a workspace member; cargoInstallHook only installs the root crate.
  cargoBuildFlags = [ "--workspace" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  nativeBuildInputs = [
    pkg-config
    cmake
    wayland-protocols
    makeWrapper
  ];
  buildInputs = guiLibs;

  nativeCheckInputs = [
    cdrtools
    p7zip
    wimlib
    dosfstools
  ];

  postInstall = ''
    install -Dm755 target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/rufix-gui \
      $out/bin/rufix-gui
    install -Dm644 ${finalAttrs.src}/packaging/appimage/rufix.desktop \
      $out/share/applications/rufix.desktop
    for size in 512 256 128 64 48 32; do
      install -Dm644 ${finalAttrs.src}/packaging/appimage/icons/rufix-$size.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/rufix.png
    done
  '';

  postFixup = ''
    for bin in rufix rufix-gui; do
      wrapProgram $out/bin/$bin \
        --prefix PATH : ${lib.makeBinPath runtimeTools} \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath guiLibs}
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Linux Rufus-like bootable Windows USB creator with unattended setup studio";
    homepage = "https://github.com/LarpEnterprises/rufix";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ wakitzinho ];
    mainProgram = "rufix";
    platforms = [ "x86_64-linux" ];
  };
})
