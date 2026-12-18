{
  runCommand,
  lib,
  nodejs,
  rea,
}:

runCommand "rea-smoke-test" { } ''
  export HOME="$TMPDIR/home"
  mkdir -p "$HOME"
  ${lib.getExe nodejs} ${./smoke-test.mjs} ${rea} ${rea.skills}
  touch "$out"
''
