{
  lib,
  bundlerApp,
  ruby_3_4,
  bundlerUpdateScript,
}:

bundlerApp {
  pname = "drake";
  ruby = ruby_3_4;
  gemdir = ./.;
  exes = [ "drake" ];

  passthru.updateScript = bundlerUpdateScript "drake";

  meta = {
    description = "Branch of Rake supporting automatic parallelizing of tasks";
    homepage = "http://quix.github.io/rake/";
    maintainers = with lib.maintainers; [
      romildo
      nicknovitski
    ];
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
}
