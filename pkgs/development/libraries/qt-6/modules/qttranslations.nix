{
  qtModule,
  python3,
  pkgsBuildBuild,
}:

let
  # lrelease has to run here, and it is built against a qtbase whose
  # translations are this very package, so drop them to break the cycle.  Take
  # it from pkgsBuildBuild, because `.override` drops the splices and a cross
  # build would otherwise end up with a qttools it cannot execute.
  qttoolsBuildBuild = pkgsBuildBuild.qt6.qttools.override {
    qtbase = pkgsBuildBuild.qt6.qtbase.override { qttranslations = null; };
    qtdeclarative = null;
  };
in
qtModule {
  pname = "qttranslations";
  nativeBuildInputs = [
    qttoolsBuildBuild
    # for translations/add_tika_to_ts.py, which generates the translations of
    # the mimetype database; cmake only warns when it is missing
    python3
  ];
  separateDebugInfo = false;
  outputs = [ "out" ];
  allowedReferences = [ "out" ];
}
