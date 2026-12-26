{
  bundlerApp,
  lib,
  bundlerUpdateScript,
}:

let
  pname = "riemann-dash";
  version = "0.2.14-unstable-2026-04-05";
in
(bundlerApp {
  inherit pname;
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
}).overrideAttrs
  {
    inherit version;
    name = "${pname}-${version}";
  }
