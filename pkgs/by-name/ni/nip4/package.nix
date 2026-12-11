{
  lib,
  stdenv,
  fetchFromGitHub,

  glib,
  gsl,
  gtk4,
  libxml2,
  vips,

  bison,
  flex,
  meson,
  ninja,
  pkg-config,
  python3,
  wrapGAppsHook4,

  imagemagick,

  versionCheckHook,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nip4";
  version = "9.2.3";

  src = fetchFromGitHub {
    owner = "libvips";
    repo = "nip4";
    tag = "v${finalAttrs.version}";
    hash = "sha256-29QloPzg3OiPf+6d0IkYgcOhW7MKle3G6dU98H+fhVM=";
  };

  postPatch = ''
    patchShebangs meson_post_install.py test/test_cli.sh
    for f in share/nip4/data/examples/*/*.ws; do
      substituteInPlace "$f" \
        --replace-quiet '$HOME/GIT/nip2/share/nip2' '$VIPSHOME/share/nip4'
    done
    for f in test/test_cli.ws test/workspaces/*.ws; do
      substituteInPlace "$f" \
        --replace-quiet "/home/john/GIT/nip4" "$PWD" \
        --replace-quiet '$HOME/GIT/nip4' "$PWD" \
        --replace-quiet "/home/john/vips/share/nip4" "$PWD/share/nip4"
    done
    # Allow 1-LSB rounding difference through LabQ quantization with lcms2 2.19.1
    substituteInPlace test/workspaces/test_colour.ws --replace-fail \
      'if max (abs (F1 - F8)) &gt; 0 then error' \
      'if max (abs (F1 - F8)) &gt; 1 then error'
    # Avoid TOCTOU race when parallel test processes initialize $HOME/.nip4-*
    substituteInPlace src/main.c \
      --replace-fail \
        'if (!mkdirf("%s/%s", get_savedir(), dir))' \
        'if (!mkdirf("%s/%s", get_savedir(), dir) && !existsf("%s/%s", get_savedir(), dir))'
    # Upstream defaults to 2 MB, which overflows on aarch64-darwin tests (main stack is 8 MB)
    substituteInPlace src/main.c \
      --replace-fail \
        '(char *) main_c_stack_base - (char *) &x > 2000000' \
        '(char *) main_c_stack_base - (char *) &x > 4000000'
  '';

  __structuredAttrs = true;
  strictDeps = true;

  mesonBuildType = "release";

  nativeBuildInputs = [
    bison
    flex
    glib
    libxml2 # xmllint for xml-stripblanks in gresources
    meson
    ninja
    pkg-config
    python3
    wrapGAppsHook4
  ];

  buildInputs = [
    glib
    gsl
    gtk4
    libxml2
    vips
  ];

  doCheck = true;

  nativeCheckInputs = [
    imagemagick
    writableTmpDirAsHomeHook
  ];

  preCheck = ''
    export VIPSHOME="$(realpath ..)"
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set VIPSHOME "$out"
      --suffix PATH : "${lib.makeBinPath [ imagemagick ]}"
    )
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^v([0-9.]+)$"
      ];
    };
  };

  meta = {
    changelog = "https://github.com/libvips/nip4/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Graphical user interface for VIPS image processing system";
    homepage = "https://github.com/libvips/nip4";
    license = lib.licenses.gpl2Plus;
    mainProgram = "nip4";
    platforms = lib.platforms.unix;
    teams = with lib.teams; [ ngi ];
  };
})
