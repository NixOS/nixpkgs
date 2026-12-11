{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  libopus,
  pytestCheckHook,
  replaceVars,
  stdenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "opuslib-next";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.1";
=======
<<<<<<< HEAD
  version = "1.3.1";
=======
  version = "1.3.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.2";
=======
  version = "1.3.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kalicyh";
    repo = "opuslib-next";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-5pfv1wMqFuduoUn3HzVuygJdnpfTY/MdXhYZ5S83B2g=";
=======
<<<<<<< HEAD
    hash = "sha256-5pfv1wMqFuduoUn3HzVuygJdnpfTY/MdXhYZ5S83B2g=";
=======
    hash = "sha256-y1ScyRrO331tYxu0ZVsijKPq53T2vgBQPHKGKNQl/Ls=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-y1ScyRrO331tYxu0ZVsijKPq53T2vgBQPHKGKNQl/Ls=";
=======
    hash = "sha256-5pfv1wMqFuduoUn3HzVuygJdnpfTY/MdXhYZ5S83B2g=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    (replaceVars ./ctypes.patch {
      libopus = "${lib.getLib libopus}/lib/libopus${stdenv.hostPlatform.extensions.sharedLibrary}";
    })
  ];

  build-system = [
    hatchling
  ];

  buildInputs = [
    libopus
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "opuslib_next"
  ];

  meta = {
    description = "Python bindings to the libopus, IETF low-delay audio codec";
    homepage = "https://github.com/kalicyh/opuslib-next";
    changelog = "https://github.com/kalicyh/opuslib-next/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ hexa ];
  };
})
