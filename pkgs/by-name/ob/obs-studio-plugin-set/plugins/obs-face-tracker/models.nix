# Data files fetched by upstream's ci/download-dlib-models.sh, kept in sync by ./update.sh.
# Each model records its license and where it goes in the plugin's data directory.
{
  lib,
  fetchurl,
}:

let
  # Upstream clones dlib-models at HEAD; ./update.sh pins its latest commit
  dlibModelsRev = "fd81b6308a6a73d4ce08859eb2f4b628a21e27a2";

  fromDlibModels =
    name: args:
    fetchurl (
      {
        url = "https://raw.githubusercontent.com/davisking/dlib-models/${dlibModelsRev}/${name}";
      }
      // args
    );
in
{
  models = {
    frontal_face_detector = fetchurl {
      url = "https://github.com/norihiro/obs-face-tracker/releases/download/0.7.0-hogdata/frontal_face_detector.dat.bz2";
      hash = "sha256-fvAxW4qJOAioyMFnfH9JtRlTjtG0IF1tJAoCdO/9KXU=";
      passthru.installPath = "dlib_hog_model/frontal_face_detector.dat";
      meta.license = lib.licenses.boost;
    };

    mmod_human_face_detector = fromDlibModels "mmod_human_face_detector.dat.bz2" {
      hash = "sha256-256eQPCSwRjV6z5kOTWyFoOBcHk1WVFVQcVqK1DZ/IQ=";
      passthru.installPath = "dlib_cnn_model/mmod_human_face_detector.dat";
      meta.license = lib.licenses.cc0;
    };

    shape_predictor_5_face_landmarks = fromDlibModels "shape_predictor_5_face_landmarks.dat.bz2" {
      hash = "sha256-bnh7vr9cnv23k/bNHwIyMMRBMwZgXyTymfEoaflapHI=";
      passthru.installPath = "dlib_face_landmark_model/shape_predictor_5_face_landmarks.dat";
      meta.license = lib.licenses.cc0;
    };

    # Trained on the iBUG 300-W dataset, whose license excludes commercial use
    shape_predictor_68_face_landmarks = fromDlibModels "shape_predictor_68_face_landmarks.dat.bz2" {
      hash = "sha256-fWY3uPNN2wwTY+CaRiiss0MUAZ7DVm/Wa4DATdppgPU=";
      passthru.installPath = "dlib_face_landmark_model/shape_predictor_68_face_landmarks.dat";
      meta.license = lib.licenses.unfree;
    };

    shape_predictor_68_face_landmarks_GTX =
      fromDlibModels "shape_predictor_68_face_landmarks_GTX.dat.bz2"
        {
          hash = "sha256-++a0i8GWqrQWQWfGDuHgtU9SfoCGW+/1d4s8dGS8xjk=";
          passthru.installPath = "dlib_face_landmark_model/shape_predictor_68_face_landmarks_GTX.dat";
          meta.license = lib.licenses.unfree;
        };
  };

  # Installed next to the models, as upstream does
  license = fromDlibModels "LICENSE" {
    hash = "sha256-ah7lQ+UoLNkGGIHt9GLm/asYHzKNpx/CyaaVCoDpTQE=";
  };

  # The 68-point models' license terms are cut from this
  readme = fromDlibModels "README.md" {
    hash = "sha256-nG0Yoqg87rwTaZeUHskTzMBUiIniREA4G9BtdFOwXjw=";
  };
}
