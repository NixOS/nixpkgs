{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  cmake,
  dlib,
  obs-studio,
  qt6,
  # Also install the 68-point landmark models, which are trained on a dataset
  # that excludes commercial use (upstream's `--nonfree` data)
  withNonfreeModels ? false,
}:

let
  dlibModels = callPackage ./models.nix { };

  installedModels =
    with dlibModels.models;
    [
      frontal_face_detector
      mmod_human_face_detector
      shape_predictor_5_face_landmarks
    ]
    ++ lib.optionals withNonfreeModels [
      shape_predictor_68_face_landmarks
      shape_predictor_68_face_landmarks_GTX
    ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "obs-face-tracker";
  version = "0.9.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "norihiro";
    repo = "obs-face-tracker";
    tag = finalAttrs.version;
    # For libvisca-ip, a fork of libvisca with VISCA over TCP and UDP
    fetchSubmodules = true;
    hash = "sha256-mlbzuXcXyw3DVPKl0sZZfLNXj9plF4pYQg+DGzKqTxw=";
  };

  postPatch = ''
    # dlib comes from nixpkgs; drop the vendored fork so its headers stay off the include path
    rm -r dlib

    # The dock uses Qt private headers, which need an explicit find_package since Qt 6.10
    substituteInPlace CMakeLists.txt \
      --replace-fail 'COMPONENTS Widgets Core Gui)' 'COMPONENTS Widgets Core Gui GuiPrivate)'

    # Mirrors upstream's ci/download-dlib-models.sh; CMake installs everything in data/
  ''
  + lib.concatMapStrings (model: ''
    mkdir -p data/${dirOf model.installPath}
    bunzip2 < ${model} > data/${model.installPath}
  '') installedModels
  + ''
    cp ${dlib.src}/LICENSE.txt data/LICENSE-dlib
    cp ${dlibModels.license} data/LICENSE-dlib-models
  ''
  + lib.optionalString withNonfreeModels ''
    awk '/^##/{p=0} /^##.*shape_predictor_68/{p=1} p' ${dlibModels.readme} > data/LICENSE-shape_predictor_68_face_landmarks
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    dlib
    obs-studio
    qt6.qtbase
  ];

  dontWrapQtApps = true;

  cmakeFlags = [
    (lib.cmakeFeature "QT_VERSION" "6")
    # Use dlib from nixpkgs; upstream's fork only trims optional dependencies
    (lib.cmakeBool "WITH_DLIB_SUBMODULE" false)
    # Defaults to ON, which installs to a portable obs-plugins/64bit layout
    (lib.cmakeBool "LINUX_PORTABLE" false)
    # Install a .plugin bundle on darwin, the only layout wrapOBS takes there
    (lib.cmakeFeature "MACOSX_PLUGIN_BUNDLE_TYPE" "BNDL")
  ];

  passthru = {
    inherit dlibModels;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Plugin for OBS Studio to track faces and crop or pan to them";
    homepage = "https://github.com/norihiro/obs-face-tracker";
    changelog = "https://github.com/norihiro/obs-face-tracker/releases/tag/${finalAttrs.version}";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.unique (
      with lib.licenses;
      [
        gpl2Only
        # Vendored libvisca-ip
        lgpl21Plus
      ]
      ++ map (model: model.meta.license) installedModels
    );
    inherit (obs-studio.meta) platforms;
  };
})
