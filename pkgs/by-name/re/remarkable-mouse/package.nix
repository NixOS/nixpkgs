{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "remarkable-mouse";
  version = "7.5.0";

  src = fetchFromGitHub {
    owner = "Evidlo";
    repo = "remarkable_mouse";
    tag = "v${finalAttrs.version}";
    hash = "sha256-c03NaYaDsn/IK3nf8o1q/fOvxE3+6yv7vihZrmxqSCs=";
  };

  pyproject = true;
  build-system = with python3Packages; [
    hatchling
  ];

  dependencies = with python3Packages; [
    screeninfo
    paramiko
    pynput
    libevdev
    tkinter
  ];

  # no tests
  doCheck = false;
  pythonImportsCheck = [ "remarkable_mouse" ];

  meta = {
    description = "Program to use a reMarkable as a graphics tablet";
    homepage = "https://github.com/evidlo/remarkable_mouse";
    changelog = "https://github.com/Evidlo/remarkable_mouse/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3;
    maintainers = [ lib.maintainers.nickhu ];
  };
})
