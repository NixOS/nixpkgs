{
  bundlerEnv,
  ruby_3_4,
  lib,
  bundlerUpdateScript,
}:

bundlerEnv rec {
  pname = "html-proofer";
  version = (import ./gemset.nix).html-proofer.version;

  ruby = ruby_3_4;
  gemdir = ./.;

  passthru.updateScript = bundlerUpdateScript pname;

  meta = {
    description = "Tool to validate HTML files";
    homepage = "https://github.com/gjtorikian/html-proofer";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    mainProgram = "htmlproofer";
  };
}
