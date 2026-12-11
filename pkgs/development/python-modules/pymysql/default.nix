{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  cryptography,
}:
buildPythonPackage (finalAttrs: {
  pname = "pymysql";
  version = "1.2.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PyMySQL";
    repo = "PyMySQL";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cvM8ykSu0z5QyA8YgrxSB9+HBjH9qsVV5TE36fYfjXg=";
  };

  build-system = [ setuptools ];

  propagatedBuildInputs = [ cryptography ];

  # Wants to connect to MySQL
  doCheck = false;

  meta = {
    description = "Pure Python MySQL Client";
    homepage = "https://github.com/PyMySQL/PyMySQL";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kalbasit ];
  };
})
