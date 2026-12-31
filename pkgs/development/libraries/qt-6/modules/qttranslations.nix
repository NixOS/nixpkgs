{
  qtModule,
  python3,
  qtbase,
  qttools,
}:

qtModule {
  pname = "qttranslations";
  buildInputs = [
    # Not for its binaries, which a cross build cannot run, but for the Qt build
    # system it propagates: this module has no qtbase of its own, and only a
    # cross built one records the QT_HOST_PATH required for a Qt cross build.
    # The runnable lrelease comes from the build platform, announced by its
    # setup hook.
    (qttools.override {
      # Avoid infinite recursion by not depending on inputs that require
      # qttranslations:
      qtbase = qtbase.override {
        qttranslations = null;
      };
      qtdeclarative = null;
    })
  ];
  nativeBuildInputs = [
    # for translations/add_tika_to_ts.py, which generates the translations of
    # the mimetype database; cmake only warns when it is missing
    python3
  ];
  separateDebugInfo = false;
  outputs = [ "out" ];
  allowedReferences = [ "out" ];
}
