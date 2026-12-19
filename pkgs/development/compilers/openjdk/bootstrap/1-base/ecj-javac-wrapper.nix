{
  classpath-bootstrap,
  ecj-bootstrap,
  jamvm-1-bootstrap,
  lib,
  replaceVars,
  runCommand,
  runtimeShell,
}:
let
  cp = "${classpath-bootstrap}/share/classpath";
in
runCommand "ecj-javac-wrapper" { meta.mainProgram = "javac"; } ''
  install -Dm755 ${
    replaceVars ./ecj-javac-wrapper.sh {
      shell = runtimeShell;
      ecjJar = "${ecj-bootstrap}/share/java/ecj-bootstrap.jar";
      jamvm = lib.getExe jamvm-1-bootstrap;
      bootclasspath = "${cp}/glibj.zip:${cp}/tools.zip";
    }
  } $out/bin/javac
''
