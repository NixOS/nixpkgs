{
  lib,
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  glibcLocales,
  gssapi,
  krb5,
  pytest-mock,
  pytestCheckHook,
  ruamel-yaml,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyspnego";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.12.4";
=======
<<<<<<< HEAD
  version = "0.12.4";
=======
  version = "0.13.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.13.0";
=======
  version = "0.12.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jborean93";
    repo = "pyspnego";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-8DHU/4IWwYV71vkhESRf5YLz1WEdZktUEcxxOsFjS9g=";
=======
<<<<<<< HEAD
    hash = "sha256-8DHU/4IWwYV71vkhESRf5YLz1WEdZktUEcxxOsFjS9g=";
=======
    hash = "sha256-p6rUf8IZTMaP7p2i4Rpk7viu8r+zNECRJqVC8ZcU2BQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-p6rUf8IZTMaP7p2i4Rpk7viu8r+zNECRJqVC8ZcU2BQ=";
=======
    hash = "sha256-8DHU/4IWwYV71vkhESRf5YLz1WEdZktUEcxxOsFjS9g=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  dependencies = [ cryptography ];

  optional-dependencies = {
    kerberos = [
      gssapi
      krb5
    ];
    yaml = [ ruamel-yaml ];
  };

  pythonImportsCheck = [ "spnego" ];

  nativeCheckInputs = [
    glibcLocales
    pytest-mock
    pytestCheckHook
  ];

  env.LC_ALL = "en_US.UTF-8";

  meta = {
    description = "Python SPNEGO authentication library";
    homepage = "https://github.com/jborean93/pyspnego";
    changelog = "https://github.com/jborean93/pyspnego/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "pyspnego-parse";
  };
})
