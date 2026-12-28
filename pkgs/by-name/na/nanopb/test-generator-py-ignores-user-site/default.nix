{
  lib,
  stdenvNoCC,
  python3,
  nanopb,
}:

# nanopb_generator.py must use the protobuf it was built against, not one from
# the user's site-packages (~/.local). Plant a broken protobuf there and make
# sure the generator still works.
stdenvNoCC.mkDerivation {
  name = "nanopb-test-generator-py-ignores-user-site";
  meta.timeout = 60;
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./simple.proto ];
  };

  buildInputs = [ nanopb ];

  dontInstall = true;
  buildPhase = ''
    # Python's setup hook (propagated through nanopb) disables the user site
    # for the whole build; undo that to model a user's interactive shell.
    unset PYTHONNOUSERSITE

    export PYTHONUSERBASE=$TMPDIR/userbase
    usersite=$PYTHONUSERBASE/${python3.sitePackages}
    mkdir -p $usersite/google/protobuf
    touch $usersite/google/__init__.py
    echo 'raise ImportError("shadowed protobuf from the user site was imported")' \
      > $usersite/google/protobuf/__init__.py

    mkdir $out
    ${nanopb}/bin/nanopb_generator.py --output-dir=$out simple.proto
  '';

  doCheck = true;
  checkPhase = ''
    grep -q SimpleMessage $out/simple.pb.c || (echo "ERROR: SimpleMessage not found in $out/simple.pb.c"; exit 1)
    grep -q SimpleMessage $out/simple.pb.h || (echo "ERROR: SimpleMessage not found in $out/simple.pb.h"; exit 1)
  '';
}
