{
  lib,
  fetchFromGitLab,
  addDriverRunpath,
  callPackage,
  hwdata,
  installShellFiles,
  kmod,
  libdrm,
  libglvnd,
  liquidctl,
  nix-update-script,
  nixosTests,
  pkg-config,
  python3Packages,
  rustPlatform,
  stress-ng,
  versionCheckHook,
  vulkan-loader,
  which,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "coolercontrold";
  version = "5.2.1";

  __structuredAttrs = true;

  src = fetchFromGitLab {
    owner = "coolercontrol";
    repo = "coolercontrol";
    tag = finalAttrs.version;
    hash = "sha256-fL5JFYPZxCNuwL3yaBjReE9fV+v7es4GPmqzaYYP190=";
  };

  postPatch = ''
    cp -r ${finalAttrs.passthru.ui}/* resources/app/
  '';

  nativeBuildInputs = [
    addDriverRunpath
    installShellFiles
    pkg-config
    python3Packages.wrapPython
  ];

  buildInputs = [ hwdata ];

  cargoHash = "sha256-YtoqMGPJ3dwvt5FxVdMn//xHgVmkZwSTqXZW08GgOwQ=";

  nativeCheckInputs = [
    liquidctl
    python3Packages.python
  ];

  postCheck = ''
    XDG_RUNTIME_DIR=$TMPDIR make test-liqctld LIQCTLD_TESTS_REQUIRED=1
  '';

  postInstall = ''
    install -Dm444 systemd/coolercontrold.service -t $out/lib/systemd/system
    substituteInPlace $out/lib/systemd/system/coolercontrold.service \
      --replace-fail /usr/bin $out/bin
    installManPage man/coolercontrold.8
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  # dlopen'd
  postFixup = ''
    addDriverRunpath $out/bin/coolercontrold
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libdrm
        libglvnd
        vulkan-loader
      ]
    } $out/bin/coolercontrold

    buildPythonPath "''${pythonPath[*]}"
    wrapProgram $out/bin/coolercontrold \
      --prefix PATH : "${
        lib.makeBinPath [
          kmod
          stress-ng
          which
        ]
      }:$program_PATH" \
      --prefix PYTHONPATH : "$program_PYTHONPATH"
  '';

  pythonPath = [ liquidctl ];

  sourceRoot = "${finalAttrs.src.name}/coolercontrold";

  passthru = {
    tests = { inherit (nixosTests) coolercontrol; };
    ui = callPackage ./ui.nix { coolercontrold = finalAttrs.finalPackage; };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "ui"
      ];
    };
  };

  meta = {
    description = "Daemon for monitoring and controlling cooling devices";
    homepage = "https://coolercontrol.org";
    changelog = "https://gitlab.com/coolercontrol/coolercontrol/-/releases/${finalAttrs.src.tag}";
    # bundles Roboto and IBM Plex fonts
    license =
      with lib.licenses;
      AND [
        gpl3Plus
        ofl
      ];
    maintainers = with lib.maintainers; [ codifryed ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "coolercontrold";
  };
})
