{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  cmake,
  pkgsCross,
  wineWow64Packages,
  mesa,
  pkg-config,
  libgbm,
  libdrm,
  vulkan-loader,
  vulkan-headers,
  pipewire,
  zenity,
  makeWrapper,
}:
let
  # Using the same approach as the `dxvk` package.
  # See https://github.com/NixOS/nixpkgs/commit/844be6467bca9884feb299d85016abecfae6d990
  # The win32 thread model is used, because windows_link_args uses `--specs`
  # and otherwise the linker argument `-lmcfgthread` set by nixpkgs gets lost
  useWin32ThreadModel =
    pkgs:
    pkgs.appendOverlays [
      (final: prev: { threads = null; })
    ];
  pkgsMingwW64 = useWin32ThreadModel pkgsCross.mingw-msvcrt-x86_64;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "spoutwire";
  version = "0.4.5";

  src = fetchFromGitHub {
    owner = "tasokait";
    repo = "spout2pw";
    rev = "v${finalAttrs.version}";
    fetchSubmodules = true;
    sha256 = "sha256-jgKvH8yLoib897n7epzzCBcNLenVaQOwY7Fn5X1hz9U=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    vulkan-headers
    libgbm
    libdrm
    vulkan-loader
    pipewire
  ];

  nativeBuildInputs = [
    meson
    ninja
    cmake
    makeWrapper
    pkg-config
    wineWow64Packages.stable
    pkgsMingwW64.stdenv.cc
  ];

  patches = [
    ./0001-mesa.patch
    ./0002-spoutwire-path.patch
    ./0003-spoutwire-usage.patch
    ./0004-tools-package.patch
    ./0005-rename.patch
    # TODO: when updating to the next version use the upstream umu-wineserver patch
  ];

  postPatch = ''
    chmod +x tools/package.sh
    patchShebangs --build tools
  '';

  mesonFlags = [
    "--cross-file=${finalAttrs.src}/misc/x86_64-w64-mingw32.txt"
    (lib.mesonBool "libpipewire_static" false)
    # linux libraries need to be in build.pkg_config_path
    (lib.mesonOption "build.pkg_config_path" (
      lib.makeSearchPathOutput "dev" "lib/pkgconfig" finalAttrs.buildInputs
    ))
  ];

  runtimeInputs = [
    zenity
  ];

  postInstall = ''
    mkdir -p $out/bin
    makeWrapper $out/share/spoutwire/spout2pw.sh $out/bin/spoutwire \
      --argv0 spoutwire \
      --prefix PATH : ${lib.makeBinPath finalAttrs.runtimeInputs}
  '';

  postFixup = ''
    substituteInPlace $out/share/spoutwire/spout2pw.sh \
      --replace-fail '@MESA_PATH@' ${mesa} \
      --replace-fail '@SPOUTWIRE_PATH@' "$out"
  '';

  meta = {
    description = "Spout2 to PipeWire video bridge";
    homepage = "https://github.com/tasokait/spout2pw";
    mainProgram = "spoutwire";
    maintainers = with lib.maintainers; [
      liquidnya
    ];
    license = lib.licenses.lgpl21Plus;
    platforms = lib.intersectLists lib.platforms.x86_64 lib.platforms.linux;
  };
})
