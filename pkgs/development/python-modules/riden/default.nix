{
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildPythonPackage,
  click,
  fetchFromGitHub,
  modbus-tk,
  poetry-core,
  pyprojectVersionPatchHook,
  pyserial,
  setuptools,
}:

buildPythonPackage rec {
  pname = "riden";
  version = "1.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "geeksville";
    repo = "riden";
    tag = version;
    hash = "sha256-uR1CsVsGn/QC4krHaxl6GqRnTPbFdRaqyMEl2RVMHPU=";
  };

  build-system = [
    poetry-core
    setuptools
  ];

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  dependencies = [
    click
    modbus-tk
    pyserial
  ];

  # Module has no tests
  doCheck = false;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  bleak,
  buildPythonPackage,
  fetchFromGitHub,
  modbus-tk,
  pytest-asyncio,
  pytestCheckHook,
  pythonOlder,
  tenacity,
  tmodbus,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "riden";
  version = "2.1.0";
  pyproject = true;

  disabled = pythonOlder "3.14";

  src = fetchFromGitHub {
    owner = "acc15";
    repo = "riden";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZGLvw0W4xNmdl/HMIqqqcHUm1ZUWny6W7TR71ffi2Fk=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv_build>=0.13.7,<0.14.0" "uv_build"
  '';

  pythonRelaxDeps = [ "bleak" ];

  build-system = [ uv-build ];

  dependencies = [
    bleak
    tmodbus
    tenacity
  ]
  ++ tmodbus.optional-dependencies.async-serial;

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)

=======
  buildPythonPackage,
  click,
  fetchFromGitHub,
  modbus-tk,
  poetry-core,
  pyprojectVersionPatchHook,
  pyserial,
  setuptools,
}:

buildPythonPackage rec {
  pname = "riden";
  version = "1.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "geeksville";
    repo = "riden";
    tag = version;
    hash = "sha256-uR1CsVsGn/QC4krHaxl6GqRnTPbFdRaqyMEl2RVMHPU=";
  };

  build-system = [
    poetry-core
    setuptools
  ];

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  dependencies = [
    click
    modbus-tk
    pyserial
  ];

  # Module has no tests
  doCheck = false;

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pythonImportsCheck = [ "riden" ];

  meta = {
    description = "Module for Riden RD power supplies";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    homepage = "https://github.com/geeksville/riden";
    changelog = "https://github.com/geeksville/Riden/releases/tag/${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    homepage = "https://github.com/acc15/riden";
    changelog = "https://github.com/acc15/riden/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    homepage = "https://github.com/geeksville/riden";
    changelog = "https://github.com/geeksville/Riden/releases/tag/${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
