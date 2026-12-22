{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  uv-build,
  urwid,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "urwid-readline";
  version = "0.17.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "rr-";
    repo = "urwid_readline";
    tag = finalAttrs.version;
    hash = "sha256-px/him33nRoIn1uNRubttR5txQcyOAhjyfnWuYYR2B0=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'uv_build>=0.13.7,<0.14' uv_build
  '';

  build-system = [ uv-build ];

  dependencies = [ urwid ];

  pythonImportsCheck = [ "urwid_readline" ];

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    changelog = "https://github.com/rr-/urwid_readline/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Textbox edit widget for urwid that supports readline shortcuts";
    homepage = "https://github.com/rr-/urwid_readline";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
