{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  nix-update-script,
  python,
  renderdoc,
  runCommand,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyrenderdocapp";
  version = "0.1.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "space928";
    repo = "pyRenderdocApp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dK5ZEyaUmYqcwDGMnSY523ZaXlvpr1MJ+29vjxE+kkU=";
  };

  build-system = [ hatchling ];

  buildInputs = [ renderdoc ];

  postPatch = ''
    # Drop the bundled RenderDoc libraries; nixpkgs provides renderdoc.
    rm -f \
      pyRenderdocApp/lib/librenderdoc.so \
      pyRenderdocApp/lib/renderdoc.dll \
      pyRenderdocApp/lib/renderdoc_64.dll
  '';

  postInstall = ''
    libDir="$out/${python.sitePackages}/pyRenderdocApp/lib"

    mkdir -p "$libDir"

    ln -s \
      "${renderdoc}/lib/librenderdoc.so" \
      "$libDir/librenderdoc.so"
  '';

  # No automated test suite: upstream only ships a top-level manual smoke
  # script (test.py) which drives a live RenderDoc session and is not
  # pytest-collectable.
  doCheck = false;

  pythonImportsCheck = [
    "pyRenderdocApp"
    "pyRenderdocApp.renderdoc_api"
    "pyRenderdocApp.renderdoc_enums"
  ];

  passthru = {
    tests.api-version =
      runCommand "pyrenderdocapp-api-version"
        {
          nativeBuildInputs = [
            (python.withPackages (_: [ finalAttrs.finalPackage ]))
          ];
        }
        ''
          python -c "from pyRenderdocApp import load_render_doc; print(load_render_doc().get_api_version())" > $out
          grep -qF "(1, 7, 0)" $out
        '';

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Python ctypes wrapper for the RenderDoc in-application API";
    homepage = "https://github.com/space928/pyRenderdocApp";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.fluffy-den ];
  };
})
