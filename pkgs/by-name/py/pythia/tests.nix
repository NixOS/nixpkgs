{
  stdenv,
  pythia,
  lhapdf,
}:

{
  # Of Pythia's examples, one that takes its PDF set from LHAPDF: Pythia
  # opens its LHAPDF plugin for that at run time, by file name alone.
  lhapdf-plugin = stdenv.mkDerivation {
    name = "${pythia.name}-test-lhapdf-plugin";

    inherit (pythia) src;

    buildInputs = [ pythia ];
    nativeCheckInputs = [ lhapdf.pdf_sets.CT14qed_proton ];

    prePatch = ''
      cd examples
    '';

    # Not with the examples' Makefile, which puts Pythia's lib directory on
    # the run path of the program itself: a program that only links Pythia
    # has to find the plugin too.
    buildPhase = ''
      runHook preBuild

      $CXX main204.cc -o main204 -lpythia8

      runHook postBuild
    '';

    doCheck = true;
    checkPhase = ''
      runHook preCheck

      ./main204

      runHook postCheck
    '';

    installPhase = ''
      runHook preInstall

      touch "$out"

      runHook postInstall
    '';
  };
}
