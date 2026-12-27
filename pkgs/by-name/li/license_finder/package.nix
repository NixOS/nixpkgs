{
  lib,
  bundlerEnv,
  bundlerUpdateScript,
  ruby_3_4,
}:

bundlerEnv {
  pname = "license_finder";

  ruby = ruby_3_4;
  gemdir = ./.;

  passthru.updateScript = bundlerUpdateScript "license_finder";

  meta = {
    description = "Find licenses for your project's dependencies";
    homepage = "https://github.com/pivotal/licensefinder";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = lib.platforms.unix;
  };
}
