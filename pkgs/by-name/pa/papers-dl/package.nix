{
  lib,
  fetchFromGitHub,
  python3Packages,
  versionCheckHook,
}:
python3Packages.buildPythonApplication {
  pname = "papers-dl";
  version = "0.0.26";
  pyproject = true;

  # The maintained fork includes open access providers and removes legacy PDF dependency pins.
  src = fetchFromGitHub {
    owner = "pirate";
    repo = "papers-dl";
    rev = "ee9cc9e715af8300caddf69cc3e98564e13615ee";
    hash = "sha256-M5XYKGp05NcxdD/xm/W0pz9iqY5psk8GdeYuYoXe+Eo=";
  };

  build-system = [ python3Packages.setuptools ];
  dependencies = with python3Packages; [
    aiohttp
    beautifulsoup4
    loguru
    pymupdf
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  # Provider integration tests contact live publishers. Run the local PDF and CLI tests in the sandbox.
  installCheckPhase = ''
    runHook preInstallCheck
    PYTHONPATH="src:$PYTHONPATH" ${python3Packages.python.interpreter} -m unittest \
      tests.test_cli tests.test_parse \
      tests.test_open_access.TestOpenAccessCLI.test_embedded_title_without_a_doi \
      tests.test_open_access.TestOpenAccessCLI.test_title_rename_preserves_pdf_bytes_and_output_directory \
      tests.test_open_access.TestOpenAccessCLI.test_long_titles_keep_distinct_complete_pdfs_in_portable_filenames
    runHook postInstallCheck
  '';

  meta = {
    description = "Find and download scientific papers by DOI, arXiv ID or URL";
    homepage = "https://github.com/pirate/papers-dl";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.pirate ];
    mainProgram = "papers-dl";
  };
}
