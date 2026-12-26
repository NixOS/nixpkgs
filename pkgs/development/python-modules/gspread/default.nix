{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core,
  google-auth,
  google-auth-oauthlib,
  pytest-vcr,
  pytest8_3CheckHook,
  strenum,
}:

buildPythonPackage (finalAttrs: {
  pname = "gspread";
  version = "6.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "burnash";
    repo = "gspread";
    tag = "v${finalAttrs.version}";
    hash = "sha256-j7UNti5N8c1mjw+1qTPIRCWJ6M4Ur0P9sG1uJnp170M=";
  };

  # https://github.com/burnash/gspread/pull/1614
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'flit_core >=3.2,<4' 'flit_core >=3.2,<5'
  '';

  nativeBuildInputs = [ flit-core ];

  propagatedBuildInputs = [
    google-auth
    google-auth-oauthlib
    strenum
  ];

  nativeCheckInputs = [
    pytest-vcr
    pytest8_3CheckHook
  ];

  pythonImportsCheck = [ "gspread" ];

  meta = {
    description = "Google Spreadsheets client library";
    homepage = "https://github.com/burnash/gspread";
    changelog = "https://github.com/burnash/gspread/blob/${finalAttrs.src.tag}/HISTORY.rst";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
