{
  lib,
  python3,
  stdenvNoCC,
  protobuf,
  version,
  generator-out,
}:
stdenvNoCC.mkDerivation {
  pname = "nanopb-generator";
  inherit version;

  dontUnpack = true;

  nativeBuildInputs = [ python3.pkgs.wrapPython ];

  propagatedBuildInputs = [
    protobuf
    python3.pkgs.nanopb-proto
  ];

  pythonPath = [ python3.pkgs.nanopb-proto ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ protobuf ])
  ];

  installPhase = ''
    mkdir -p $out/bin
    cp ${generator-out}/bin/{protoc-gen-nanopb,nanopb_generator,nanopb_generator.py} $out/bin/
    chmod +w $out/bin/*

    # These shims import the sibling nanopb_generator.py, which becomes a bash
    # wrapper once wrapped; import the installed python module instead.
    substituteInPlace $out/bin/protoc-gen-nanopb $out/bin/nanopb_generator \
      --replace-fail "from nanopb_generator import *" \
                     "from nanopb.generator.nanopb_generator import *"

    wrapPythonPrograms

    # Callers such as CMake run nanopb_generator.py with their own Python, so it
    # must stay a Python script; the patched script adds the module paths itself.
    mv $out/bin/.nanopb_generator.py-wrapped $out/bin/nanopb_generator.py
  '';
}
