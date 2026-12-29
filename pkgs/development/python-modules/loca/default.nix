{
  lib,
  buildPythonPackage,
  fetchFromSourcehut,
  flit-core_3,
}:

buildPythonPackage (finalAttrs: {
  pname = "loca";
  version = "2.0.1";
  pyproject = true;

  src = fetchFromSourcehut {
    owner = "~cnx";
    repo = "loca";
    tag = finalAttrs.version;
    hash = "sha256-D/FkukYDAqwwa412lFKVoDb9f+BO/yzDtwE1PniN0tA=";
  };

  # platform.java_ver was removed in Python 3.15 and only matters on Jython
  postPatch = ''
    substituteInPlace loca/__init__.py \
      --replace-fail "import java_ver, system" "import system" \
      --replace-fail "java_ver(osinfo=(system(), ''', '''))[-1][0]" "system()"
  '';

  build-system = [ flit-core_3 ];

  doCheck = false; # all checks are static analyses
  pythonImportsCheck = [ "loca" ];

  meta = {
    description = "Local locations";
    homepage = "https://pypi.org/project/loca";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.McSinyx ];
  };
})
