{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  cloudpickle,
  fastcore,
  fastdownload,
  fastprogress,
  fasttransform,
  matplotlib,
  packaging,
  pandas,
  pillow,
  plum-dispatch,
  pyyaml,
  requests,
  scikit-learn,
  scipy,
  spacy,
  torch,
  torchvision,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastai";
  version = "2.8.12";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fastai";
    repo = "fastai";
    tag = finalAttrs.version;
    hash = "sha256-VTyBBU3yCW08VxJbKASo0vwTudj/g81FwiOVqplaqqw=";
  };

  # Plum 2.11 removed this private resolver:
  # https://github.com/beartype/plum/pull/303
  postPatch = ''
    substituteInPlace fastai/data/core.py \
      --replace-fail \
        'show_batch._resolve_method_with_cache((x_typ, y_typ, samples_typ))[0]' \
        'show_batch.invoke(x_typ, y_typ, samples_typ)'
  '';

  build-system = [
    setuptools
  ];

  pythonRelaxDeps = [
    # The upper bound was added for a compiled-wheel regression fixed in 2.10.1:
    # https://github.com/fastai/fastai/pull/4166
    # https://github.com/beartype/plum/pull/319
    "plum-dispatch"
  ];
  dependencies = [
    cloudpickle
    fastcore
    fastdownload
    fastprogress
    fasttransform
    matplotlib
    packaging
    pandas
    pillow
    plum-dispatch
    pyyaml
    requests
    scikit-learn
    scipy
    spacy
    torch
    torchvision
  ];

  pythonImportsCheck = [ "fastai" ];

  # Tests fail at collection with:
  #   fixture 'f' not found
  doCheck = false;

  meta = {
    description = "Fastai deep learning library";
    homepage = "https://github.com/fastai/fastai";
    mainProgram = "configure_accelerate";
    changelog = "https://github.com/fastai/fastai/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ rxiao ];
  };
})
