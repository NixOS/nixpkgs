{
  lib,
  stdenvNoCC,
  nanopb,
}:

# nanopb_generator.py must work standalone: it shells out to protoc, so it has
# to bring protoc along instead of relying on the caller's PATH. Nothing here
# puts nanopb (and its propagated protobuf) on PATH on purpose.
stdenvNoCC.mkDerivation {
  name = "nanopb-test-generator-py-without-protoc";
  meta.timeout = 60;
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./simple.proto ];
  };

  dontInstall = true;
  buildPhase = ''
    if command -v protoc >/dev/null; then
      echo "ERROR: protoc is on PATH, this test would not prove anything"
      exit 1
    fi

    mkdir $out
    ${nanopb}/bin/nanopb_generator.py --output-dir=$out simple.proto
  '';

  doCheck = true;
  checkPhase = ''
    grep -q SimpleMessage $out/simple.pb.c || (echo "ERROR: SimpleMessage not found in $out/simple.pb.c"; exit 1)
    grep -q SimpleMessage $out/simple.pb.h || (echo "ERROR: SimpleMessage not found in $out/simple.pb.h"; exit 1)
  '';
}
