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
    cp ${generator-out}/bin/{protoc-gen-nanopb,nanopb_generator} $out/bin/
    chmod +w $out/bin/*

    # These shims import the sibling nanopb_generator.py, which becomes a bash
    # wrapper once wrapped; import the installed python module instead.
    substituteInPlace $out/bin/protoc-gen-nanopb $out/bin/nanopb_generator \
      --replace-fail "from nanopb_generator import *" \
                     "from nanopb.generator.nanopb_generator import *"

    wrapPythonPrograms

    # avoid wrapping the python script, as otherwise it becomes
    # a shell script and breaks things when ran through python
    cp ${generator-out}/bin/nanopb_generator.py $out/bin/
  '';
}
