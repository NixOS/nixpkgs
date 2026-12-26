# Stages 3 to 5: the compiler proper compiled from the pristine source by the
# native compiler of the stage before, as stage 2 is compiled by stage 1.
# Stage 5 stops at .hi and .hc files, which the fixed-point check compares
# with stage 4's.
{
  lib,
  stage2,
  compiler,
  stage,
  link ? true,
}:

let
  name = "stage${toString stage}";
  hc = stage2.mkHc {
    stage = name;
    ghc = lib.getExe compiler;
    optFlags = "-O";
  };
in
if link then
  stage2.linked {
    stage = name;
    inherit hc;
  }
else
  hc
