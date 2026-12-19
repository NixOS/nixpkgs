{
  lib,
  stdenv,
  fetchFromGitHub,
  buildPythonPackage,
  libmediainfo,
  pdm-backend,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pymediainfo";
  version = "8.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sbraz";
    repo = "pymediainfo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LSxYDUmQXhWbHPjhdnv9IH3A7w0RjjeGMe2iVYeugRU=";
  };

  postPatch = ''
    substituteInPlace src/pymediainfo/__init__.py \
      --replace-fail "libmediainfo.0.dylib" \
                "${libmediainfo}/lib/libmediainfo.0${stdenv.hostPlatform.extensions.sharedLibrary}" \
      --replace-fail "libmediainfo.dylib" \
                "${libmediainfo}/lib/libmediainfo${stdenv.hostPlatform.extensions.sharedLibrary}" \
      --replace-fail "libmediainfo.so.0" \
                "${libmediainfo}/lib/libmediainfo${stdenv.hostPlatform.extensions.sharedLibrary}.0"
  '';

  build-system = [ pdm-backend ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  disabledTests = [
    # Path to mediainfo library is patched in such a way that tests break
    "test_get_library_path"
    "test_library_file_keywords"
  ]
  ++ lib.optionals stdenv.buildPlatform.isDarwin [
    # Cannot open a socket on darwin
    "test_parse_url"
  ];

  pythonImportsCheck = [ "pymediainfo" ];

  meta = {
    description = "Python wrapper for the mediainfo library";
    homepage = "https://github.com/sbraz/pymediainfo";
    changelog = "https://github.com/sbraz/pymediainfo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ philipdb ];
  };
})
