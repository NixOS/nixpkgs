{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  fetchpatch,

  # build-system
  hatchling,

  # nativeBuildInputs
  beets-minimal,

  # tests
  pytestCheckHook,
  pytest-cov-stub,
  mock,
  pillow,
  tomli,
  typeguard,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage rec {
  pname = "beets-alternatives";
  version = "0.14.5";
  pyproject = true;

  src = fetchFromGitHub {
    repo = "beets-alternatives";
    owner = "geigerzaehler";
    tag = "v${version}";
    hash = "sha256-PcaEvQRZoJ+iKlnCGoxz2ikJ2QAJKFDVKF29GSgDp/U=";
  };

  patches = [
    # Fixes test failure described at:
    # https://github.com/geigerzaehler/beets-alternatives/issues/313
    # PR:
    # https://github.com/geigerzaehler/beets-alternatives/pull/315
    (fetchpatch {
      url = "https://github.com/geigerzaehler/beets-alternatives/commit/98637bd9355638e7b59b0b507e92200f3026b432.patch";
      hash = "sha256-s3/0EzqzBDK+8EXTnwzoLaXIJmuY/13Zl3OAQbz1ZhI=";
    })
  ];

  build-system = [
    hatchling
  ];

  nativeBuildInputs = [
    beets-minimal
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
    mock
    pillow
    tomli
    typeguard
    writableTmpDirAsHomeHook
  ];

  meta = {
    description = "Beets plugin to manage external files";
    homepage = "https://github.com/geigerzaehler/beets-alternatives";
    changelog = "https://github.com/geigerzaehler/beets-alternatives/blob/v${version}/CHANGELOG.md";
    maintainers = with lib.maintainers; [
      aszlig
      lovesegfault
    ];
    license = lib.licenses.mit;
  };
}
