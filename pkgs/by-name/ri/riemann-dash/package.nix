{
  bundlerApp,
  ruby_3_4,
  lib,
  bundlerUpdateScript,
}:

bundlerApp {
  pname = "riemann-dash";
  ruby = ruby_3_4;
  gemdir = ./.;
  exes = [ "riemann-dash" ];

  passthru.updateScript = bundlerUpdateScript "riemann-dash";

  meta = {
    description = "JavaScript, websockets-powered dashboard for Riemann";
    homepage = "https://github.com/riemann/riemann-dash";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      nicknovitski
    ];
    platforms = lib.platforms.unix;
  };
}
