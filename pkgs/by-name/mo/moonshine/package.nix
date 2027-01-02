{
  _experimental-update-script-combinators,
  aws-lc,
  bash,
  bubblewrap,
  cmake,
  fetchFromGitHub,
  lib,
  libGL,
  libgbm,
  libopus,
  libx11,
  libxkbcommon,
  libxres,
  makeBinaryWrapper,
  nix-update-script,
  pipewire,
  pkg-config,
  rustPlatform,
  shaderc,
  sqlite,
  stdenv,
  versionCheckHook,
  vulkan-loader,
  wireplumber,
  writableTmpDirAsHomeHook,
  xwayland,
}:

let
  wsiArch = stdenv.hostPlatform.uname.processor;

  ferriscope-wsi = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "ferriscope-wsi";
    version = "0.6.3";

    src = fetchFromGitHub {
      owner = "hgaiser";
      repo = "ferriscope";
      tag = "v${finalAttrs.version}";
      hash = "sha256-UpMfWUMQ5qxoBu2SvrbOMdvJLh86coF35XahMy8ea/c=";
    };

    __structuredAttrs = true;

    cargoHash = "sha256-dUtULcc0JN593N5i4ZY00Y/6fUYbNjq3ECpfJnarTKQ=";

    nativeBuildInputs = [
      pkg-config
    ];

    buildInputs = [
      libgbm
      libxkbcommon
      shaderc
    ];

    cargoBuildFlags = [
      "-p"
      "ferriscope-wsi"
    ];

    checkFlags = [
      # /dev/dri/renderD128 is not accessible in the sandbox
      "--skip=shell::render::elements::gpu_tests::picked_formats_allocate_above_1440p"
    ];

    postInstall = ''
      if [[ ! -f "$out/lib/libferriscope_wsi.so" ]]; then
        echo "libferriscope_wsi.so does not exist at the expected location "
        exit 1
      fi

      mkdir -p "$out/share/vulkan/implicit_layer.d"
      sed -e "s|@ARCH@|${wsiArch}|g" \
        -e "s|@LIBRARY_PATH@|$out/lib/libferriscope_wsi.so|g" \
        tools/wsi/VkLayer_FERRISCOPE_wsi.json.in \
        > "$out/share/vulkan/implicit_layer.d/VkLayer_FERRISCOPE_wsi.${wsiArch}.json"
    '';

    meta = {
      description = "Rust implementation of gamescope";
      homepage = "https://github.com/hgaiser/ferriscope";
      license = lib.licenses.bsd2;
      platforms = lib.platforms.linux;
    };
  });
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "moonshine";
  version = "0.24.0";

  src = fetchFromGitHub {
    owner = "hgaiser";
    repo = "moonshine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-brJhSDuT1JqQCNMHEH2FNesERLT4VJaXoAVylCdNbSw=";
  };

  __structuredAttrs = true;

  cargoHash = "sha256-uqobp+QzKMKiFDoLeeqBey/OiZP8WHlkBaScWLXlnyQ=";

  cargoBuildFlags = [
    "-p"
    "moonshine"
  ];

  checkFlags = [
    # no sysfs in the nix sandbox
    "--skip=sandbox::devices::tests::finds_the_sysfs_folder_of_a_node"
  ];

  nativeBuildInputs = [
    cmake
    makeBinaryWrapper
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    bash
    libgbm
    libopus
    libxkbcommon
    pipewire
    shaderc
    sqlite
  ];

  postPatch = ''
    grep -q 'hgaiser/ferriscope/${ferriscope-wsi.src.tag}' flake.nix || {
      echo "ERROR: ferriscope-wsi tag needs update (must match flake.nix)"
      exit 1
    }
  '';

  postInstall = ''
    install -Dm755 dist/moonshine-gamescope "$out/bin/moonshine-gamescope"

    install -Dm644 -t "$out/share/vulkan/implicit_layer.d" \
      "${ferriscope-wsi}/share/vulkan/implicit_layer.d/VkLayer_FERRISCOPE_wsi.${wsiArch}.json"

    # udev rules for input
    install -Dm644 dist/60-moonshine.rules "$out/lib/udev/rules.d/60-moonshine.rules"
    install -Dm644 dist/72-moonshine-isolation.rules "$out/lib/udev/rules.d/72-moonshine-isolation.rules"

    # polkit rule for sleep inhibitor
    install -Dm644 dist/50-moonshine-inhibit-sleep.rules \
      "$out/share/polkit-1/rules.d/50-moonshine-inhibit-sleep.rules"
    install -Dm644 dist/51-moonshine-power.rules \
      "$out/share/polkit-1/rules.d/51-moonshine-power.rules"

    # systemd service
    install -d "$out/lib/systemd/system"
    substitute \
      dist/moonshine@.service "$out/lib/systemd/system/moonshine@.service" \
      --replace-fail /usr/bin/start-moonshine.sh "$out/bin/start-moonshine.sh" \
      --replace-fail 'Group=%i' 'Group=users'

    # startup script used by the systemd service
    patchShebangs --host dist
    substitute \
      dist/start-moonshine.sh "$out/bin/start-moonshine.sh" \
      --replace-fail /usr/bin/moonshine "$out/bin/moonshine"
    chmod 755 "$out/bin/start-moonshine.sh"
  '';

  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        # Required by Steam focus protocol (x11_focus.rs)
        libx11
        libxres
      ]
    } "$out/bin/moonshine"

    # xwayland is effectively mandatory; moonshine *can* technically
    # run without it, but many games won't work.
    wrapProgram "$out/bin/moonshine" --prefix PATH : ${
      lib.makeBinPath [
        bubblewrap
        pipewire
        wireplumber
        xwayland
      ]
    }
  '';

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    inherit ferriscope-wsi;
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script { })
      (nix-update-script { attrPath = "moonshine.ferriscope-wsi"; })
    ];
  };

  meta = {
    description = "Headless streaming server for Moonlight clients";
    longDescription = ''
      Moonshine lets you stream games from your PC to any device running Moonlight.
      Your keyboard, mouse, and controller inputs are sent back to the host so you
      can play games remotely as if you were sitting in front of it.
    '';
    homepage = "https://github.com/hgaiser/moonshine";
    changelog = "https://github.com/hgaiser/moonshine/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      neobrain
      anish
    ];
    mainProgram = "moonshine";
    platforms = lib.platforms.linux;
  };
})
