{
  lib,
  bundlerApp,
  ruby_3_4,
  bundlerUpdateScript,
}:

bundlerApp {
  pname = "cddlc";
  ruby = ruby_3_4;

  gemdir = ./.;

  exes = [ "cddlc" ];

  passthru.updateScript = bundlerUpdateScript "cddlc";

  meta = {
    description = "CDDL conversion utilities";
    homepage = "https://github.com/cabo/cddlc";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "cddlc";
  };
}
