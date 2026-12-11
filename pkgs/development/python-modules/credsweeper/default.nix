{
  lib,
  stdenv,
  base58,
  beautifulsoup4,
  bech32,
  brotli,
  buildPythonPackage,
  colorama,
  cryptography,
  deepdiff,
  fetchFromGitHub,
  gitpython,
  hatchling,
  humanfriendly,
  hypothesis,
  lxml,
  lz4,
  numpy,
  odfpy,
  onnxruntime,
  openpyxl,
  pandas,
  pdfminer-six,
  psutil,
  pybase62,
  pygments,
  pyjks,
  pysquashfsimage,
  pytestCheckHook,
  python-dateutil,
  python-docx,
  python-pptx,
  pythonOlder,
  pyxlsb,
  pyyaml,
  rpmfile,
  striprtf,
  tabulate,
  tqdm,
  versionCheckHook,
  whatthepatch,
  xlrd,
  zstandard,
}:

buildPythonPackage (finalAttrs: {
  pname = "credsweeper";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.20.1";
=======
<<<<<<< HEAD
  version = "1.20.1";
=======
  version = "1.20.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.20.2";
=======
  version = "1.20.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Samsung";
    repo = "CredSweeper";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-EgpoeqEvBFZ4DaouancipPuCIVr9+kFvApzGYOMSP1c=";
=======
<<<<<<< HEAD
    hash = "sha256-EgpoeqEvBFZ4DaouancipPuCIVr9+kFvApzGYOMSP1c=";
=======
    hash = "sha256-T1YCbplO9LlU9HjYVyvGYSrWdEoSOOdz/nx7Go6KhRg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-T1YCbplO9LlU9HjYVyvGYSrWdEoSOOdz/nx7Go6KhRg=";
=======
    hash = "sha256-EgpoeqEvBFZ4DaouancipPuCIVr9+kFvApzGYOMSP1c=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ hatchling ];

  dependencies = [
    base58
    beautifulsoup4
    bech32
    brotli
    colorama
    cryptography
    gitpython
    humanfriendly
    lxml
    lz4
    numpy
    odfpy
    onnxruntime
    openpyxl
    pandas
    pdfminer-six
    pybase62
    pygments
    pyjks
    pysquashfsimage
    python-dateutil
    python-docx
    python-pptx
    pyxlsb
    pyyaml
    rpmfile
    striprtf
    tqdm
    whatthepatch
    xlrd
  ]
  ++ lib.optionals (pythonOlder "3.14") [
    zstandard
  ];

  nativeCheckInputs = [
    deepdiff
    hypothesis
    psutil
    pytestCheckHook
    tabulate
    versionCheckHook
  ];

  pythonImportsCheck = [ "credsweeper" ];

  disabledTests = [
    # Probability tests
    "test_data_p"
    "test_data_scan_depth_3_pedantic_p"
    "test_data_scan_doc_p"
    "test_data_scan_no_filters_p"
    "test_data_scan_output_p"
    "test_depth_n"
    "test_depth_p"
    "test_match_n"
    "test_multi_jobs_p"
    "test_rules_ml_p"

    # Hang indefinitely on some CPUs
    "TestInt"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox:
    # RuntimeError: Failed to initialize cpuinfo!
    "test_external_ml_n"
    "test_external_ml_p"
    "test_import_config_n"
    "test_import_config_p"
    "test_it_works_n"
    "test_log_n"
    "test_log_p"
    "test_sqlite_injection_n"
  ];

  meta = {
    description = "Tool to detect credentials in any directories or files";
    homepage = "https://github.com/Samsung/CredSweeper";
    changelog = "https://github.com/Samsung/CredSweeper/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "credsweeper";
  };
})
