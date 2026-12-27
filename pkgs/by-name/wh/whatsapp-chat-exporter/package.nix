{
  lib,
  python3Packages,
  fetchFromGitHub,
  addBinToPathHook,
  versionCheckHook,
  nix-update-script,
  withMediaTimestamp ? true,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "whatsapp-chat-exporter";
  version = "0.14.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "KnugiHK";
    repo = "Whatsapp-Chat-Exporter";
    tag = finalAttrs.version;
    hash = "sha256-d/8M2ICQyaL4dWsn9eyn+Oo1aT2QUJY4JgmueT/Rd30=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies =
    with python3Packages;
    [
      jinja2
      tqdm
    ]
    ++ finalAttrs.passthru.optional-dependencies.android_backup
    ++ lib.optionals withMediaTimestamp finalAttrs.passthru.optional-dependencies.media_timestamp;

  nativeCheckInputs = [
    addBinToPathHook
    versionCheckHook
  ]
  ++ (with python3Packages; [
    beautifulsoup4
    pytestCheckHook
  ]);

  disabledTestPaths = [
    # requires Nuitka to produce a onefile binary
    "tests/test_nuitka_binary.py"
  ];

  pythonImportsCheck = [ "Whatsapp_Chat_Exporter" ];

  versionCheckProgramArg = "--help";

  passthru = {
    optional-dependencies = with python3Packages; {
      android_backup = [
        javaobj-py3
        pycryptodome
      ];
      media_timestamp = [
        piexif
        pillow
      ];
    };
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://github.com/KnugiHK/Whatsapp-Chat-Exporter";
    description = "WhatsApp database parser";
    changelog = "https://github.com/KnugiHK/Whatsapp-Chat-Exporter/releases/tag/${finalAttrs.version}";
    longDescription = ''
      A customizable Android and iPhone WhatsApp database parser that will give
      you the history of your WhatsApp conversations in HTML and JSON. Android
      Backup Crypt12, Crypt14 and Crypt15 supported.
    '';
    license = lib.licenses.mit;
    mainProgram = "wtsexporter";
    maintainers = with lib.maintainers; [
      bbenno
    ];
  };
})
