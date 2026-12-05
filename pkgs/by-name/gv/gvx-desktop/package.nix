{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  zig_0_17,
  copyDesktopItems,
  makeDesktopItem,
  libGL,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxrender,
  vulkan-loader,
  wayland,
  docker-client,
  docker-buildx,
  docker-compose,
  nix-update-script,
  withDockerCli ? true,
}:

let
  appId = "io.github.ironpark.gvx-desktop";

  # Opened at run time with dlopen by the window and GL code (ggwd, ggfx)
  # from the executable.
  runtimeLibs = [
    libGL
    libx11
    libxcursor
    libxext
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxrender
    wayland
  ];
in
buildGoModule (finalAttrs: {
  pname = "gvx-desktop";
  version = "0.14.1";

  src = fetchFromGitHub {
    owner = "ironpark";
    repo = "gvx-desktop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sAdnApZkSq1PIt4QVfD3PYifhHOiyx+vJMpBWKiTW+4=";
  };

  # The Zig sources of the Vulkan driver are part of the ggfx module but not
  # of any Go package, so `go mod vendor` would leave them out.
  proxyVendor = true;
  vendorHash = "sha256-LVS94DNpRB5gXugmdPxkZ5BOkImRO0HFe/FCOfUUY58=";

  subPackages = [ "." ];

  nativeBuildInputs = [
    copyDesktopItems
    zig_0_17
  ];

  # As upstream's release build: purego loads every system library at run
  # time, so no C toolchain is involved.
  env.CGO_ENABLED = 0;

  # ggfxnoembed leaves the prebuilt driver out of the binary; LibraryPath,
  # relative to the executable's directory, points at the one built below.
  tags = [
    "ggfxzig"
    "ggfxnoembed"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
    "-X github.com/ironpark/ggui.buildID=${appId}"
    "-X github.com/ironpark/ggfx/internal/graphicsdriver/zigdriver.LibraryPath=../lib/gvx-desktop/libggfx_driver.so"
    # patchelf breaks this executable (it moves .dynamic into the read-only
    # text segment), so its RUNPATH comes from Go's linker instead.
    "-r ${lib.makeLibraryPath runtimeLibs}"
  ];

  # The sandboxes' network init is committed prebuilt for both architectures;
  # build it again from its source, as `go generate` does upstream.
  preBuild = ''
    (cd internal/overlay/guest && go run ./mkguest)
  '';

  # Build ggfx's native Vulkan driver from the version go.mod selects, as
  # ggfx's scripts/build-zig-prebuilt.sh builds the copies it ships.
  postBuild = ''
    ggfxDir=$(go list -m -f '{{.Dir}}' github.com/ironpark/ggfx)
    cp -r --no-preserve=mode "$ggfxDir/zig" "$NIX_BUILD_TOP/ggfx-zig"
    export ZIG_GLOBAL_CACHE_DIR="$NIX_BUILD_TOP/.zig-global-cache"
    (
      cd "$NIX_BUILD_TOP/ggfx-zig"
      zig build \
        -j$NIX_BUILD_CORES \
        -Dtarget=${stdenv.hostPlatform.parsed.cpu.name}-linux-gnu \
        -Dcpu=baseline \
        -Doptimize=ReleaseFast \
        -Dstrip=true \
        --prefix "$NIX_BUILD_TOP/ggfx-driver"
    )
  '';

  preCheck = ''
    # Test every package, not only the one that is built.
    unset subPackages
    # gostty writes its native library into the user's cache directory when
    # the package initializes.
    export HOME=$(mktemp -d)
  '';

  # Built only with the e2e tag, to drive a real rungvx.
  excludedPackages = [ "e2e" ];

  # Searches Docker Hub.
  checkFlags = [ "-skip=^TestDockerScope_SSRFNetworkPermCrossArchTagReservedNSAndDigest$" ];

  postInstall = ''
    install -Dm755 "$NIX_BUILD_TOP/ggfx-driver/lib/libggfx_driver.so" \
      -t $out/lib/gvx-desktop
    install -Dm644 assets/gvx-desktop-icon.svg \
      $out/share/icons/hicolor/scalable/apps/${appId}.svg
  ''
  # The app links these into ~/.gvx/bin and ~/.gvx/cli-plugins, looking for
  # them beside itself as upstream's packages ship them.
  + lib.optionalString withDockerCli ''
    mkdir -p $out/lib/gvx-desktop/{bin,cli-plugins}
    ln -s ${lib.getExe docker-client} $out/lib/gvx-desktop/bin/docker
    ln -s ${docker-buildx}/libexec/docker/cli-plugins/docker-buildx \
      $out/lib/gvx-desktop/cli-plugins/docker-buildx
    ln -s ${docker-compose}/libexec/docker/cli-plugins/docker-compose \
      $out/lib/gvx-desktop/cli-plugins/docker-compose
  '';

  # --shrink-rpath would drop what only dlopen uses, and rewriting the Go
  # executable with patchelf breaks it.
  dontPatchELF = true;

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]} \
      $out/lib/gvx-desktop/libggfx_driver.so
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    # Runs every package's init, which loads the terminal's native library,
    # and parses the flags; nothing more happens without a display.
    HOME=$(mktemp -d) $out/bin/gvx-desktop -h
    runHook postInstallCheck
  '';

  desktopItems = [
    (makeDesktopItem {
      name = appId;
      desktopName = "GVX Desktop";
      genericName = "Container Manager";
      comment = finalAttrs.meta.description;
      exec = "gvx-desktop";
      icon = appId;
      categories = [ "Development" ];
      startupWMClass = appId;
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Run and manage gvx sandboxes: Linux containers with no VM or daemon";
    homepage = "https://github.com/ironpark/gvx-desktop";
    changelog = "https://github.com/ironpark/gvx-desktop/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      # The terminal's native library (libgostty_zigo.so) comes prebuilt in
      # the gostty Go module and is embedded as is.
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [ DPS0340 ];
    mainProgram = "gvx-desktop";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
