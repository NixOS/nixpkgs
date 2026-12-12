{
  runCommand,
  lib,
  nodejs_24,
  rea,
}:

runCommand "rea-smoke-test" { } ''
  export HOME="$TMPDIR/home"
  mkdir -p "$HOME"
  ${lib.getExe nodejs_24} ${./smoke-test.mjs} ${rea} ${rea.skills}
  touch "$out"
''
