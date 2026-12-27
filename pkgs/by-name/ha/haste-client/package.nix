{
  lib,
  bundlerApp,
  ruby_3_4,
}:

bundlerApp {
  pname = "haste";
  ruby = ruby_3_4;
  gemdir = ./.;
  exes = [ "haste" ];

  meta = {
    description = "Command line interface to the AnyStyle Parser and Finder";
    homepage = "https://rubygems.org/gems/haste";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "haste";
  };
}
