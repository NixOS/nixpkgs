{
  lib,
  buildPythonPackage,
  pytestCheckHook,
  fetchFromGitHub,
  fetchpatch,
  replaceVars,
  exiftool,
  ffmpeg_8,
  setuptools,
  wrapGAppsHook3,
  gdk-pixbuf,
  gnome,
  gobject-introspection,
  librsvg,
  poppler_gi,
  webp-pixbuf-loader,
  mutagen,
  pygobject3,
  pycairo,
  dolphinIntegration ? false,
  kdePackages,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "mat2";
  version = "0.15.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jvoisin";
    repo = "mat2";
    tag = finalAttrs.version;
    hash = "sha256-8i0ZGIy1yFPXk3WX5li4m9wZvSB6V4hX+D3rMGL4WLQ=";
  };

  patches = [
    # hardcode paths to some binaries
    (replaceVars ./paths.patch {
      exiftool = lib.getExe exiftool;
      ffmpeg = lib.getExe ffmpeg_8;
      kdialog = if dolphinIntegration then lib.getExe kdePackages.kdialog else null;
      # replaced in postPatch
      mat2 = null;
      mat2svg = null;
    })
    # the executable shouldn't be called .mat2-wrapped
    ./executable-name.patch
    # hardcode path to mat2 executable
    ./tests.patch
    # https://github.com/jvoisin/mat2/commit/4d2ec1523b058629a2b95fac9468d1218d7f7799
    (fetchpatch {
      url = "https://github.com/jvoisin/mat2/commit/4d2ec1523b058629a2b95fac9468d1218d7f7799.patch";
      hash = "sha256-+YXmPvQIazuHIiDIQYYEZTURBJSM6e7zVElFUZT9WOs=";
    })
  ];

  postPatch = ''
    substituteInPlace dolphin/mat2.desktop \
      --replace "@mat2@" "$out/bin/mat2" \
      --replace "@mat2svg@" "$out/share/icons/hicolor/scalable/apps/mat2.svg"
  '';

  build-system = [ setuptools ];

  nativeBuildInputs = [
    gobject-introspection
    wrapGAppsHook3
  ];

  buildInputs = [
    gdk-pixbuf
    poppler_gi
  ];

  dependencies = [
    mutagen
    pygobject3
    pycairo
  ];

  postInstall = ''
    export GDK_PIXBUF_MODULE_FILE="${
      gnome._gdkPixbufCacheBuilder_DO_NOT_USE {
        extraLoaders = [
          librsvg
          webp-pixbuf-loader
        ];
      }
    }"

    install -Dm 444 data/mat2.svg -t "$out/share/icons/hicolor/scalable/apps"
    install -Dm 444 doc/mat2.1 -t "$out/share/man/man1"
  ''
  + lib.optionalString dolphinIntegration ''
    install -Dm 444 dolphin/mat2.desktop -t "$out/share/kservices5/ServiceMenus"
  '';

  nativeCheckInputs = [ pytestCheckHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Handy tool to trash your metadata";
    homepage = "https://github.com/jvoisin/mat2";
    changelog = "https://github.com/jvoisin/mat2/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.lgpl3Plus;
    mainProgram = "mat2";
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
