{
  lib,
  bundlerApp,
  ruby_3_4,
}:

bundlerApp {
  pname = "3llo";
  ruby = ruby_3_4;

  gemdir = ./.;

  exes = [ "3llo" ];

  meta = {
    description = "Trello interactive CLI on terminal";
    license = lib.licenses.mit;
    homepage = "https://github.com/qcam/3llo";
    maintainers = [ ];
  };
}
