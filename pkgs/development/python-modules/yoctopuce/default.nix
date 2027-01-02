{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  libyapi,
  python,
}:

buildPythonPackage (finalAttrs: {
  pname = "yoctopuce";
  version = "2.1.16772";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-M3Cm5uoemUVccFIAxb+v3urKbiP/r0vpaqCLsUmDauQ=";
  };

  # Use libyapi built from source instead of the bundled prebuilt binaries.
  postPatch = ''
    substituteInPlace yoctopuce/yocto_api.py \
      --replace-fail '    _yApiCLibFile = ""' \
                     '    _yApiCLibFile = "${lib.getLib libyapi}/lib/libyapi.so.1"'
  '';

  build-system = [ hatchling ];

  postInstall = ''
    rm -r $out/${python.sitePackages}/yoctopuce/cdll
  '';

  pythonImportsCheck = [ "yoctopuce.yocto_api" ];

  meta = {
    description = "Official Yoctopuce library for Python";
    homepage = "https://www.yoctopuce.com/EN/libraries.php";
    changelog = "https://www.yoctopuce.com/EN/release_notes.php?sessionid=-1&file=YoctoLib.python.57762.zip";
    downloadPage = "https://github.com/yoctopuce/yoctolib_python";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ bohreromir ];
    inherit (libyapi.meta) platforms;
  };
})
