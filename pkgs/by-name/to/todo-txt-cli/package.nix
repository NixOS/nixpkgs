{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
}:
let
  version = "2.13.0";
in
stdenv.mkDerivation {
  pname = "todo.txt-cli";
  inherit version;

  src = fetchurl {
    url = "https://github.com/todotxt/todo.txt-cli/releases/download/v${version}/todo.txt_cli-${version}.tar.gz";
    sha256 = "sha256-07klQ0ApqsISITwQP7ZXOk+WDHTdRno++sm9mv6J0V8=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  # Shebang of bin/todo.sh
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    install -vd $out/bin
    install -vm 755 todo.sh $out/bin
    install -vd $out/share/bash-completion/completions
    install -vm 644 todo_completion $out/share/bash-completion/completions/todo
    install -vd $out/etc/todo
    install -vm 644 todo.cfg $out/etc/todo/config
  '';

  meta = {
    description = "Simple plaintext todo list manager";
    homepage = "http://todotxt.com";
    license = lib.licenses.gpl3;
    mainProgram = "todo.sh";
    platforms = lib.platforms.all;
  };
}
