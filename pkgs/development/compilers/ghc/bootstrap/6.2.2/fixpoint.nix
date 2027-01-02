# The fixed-point check: the C that stage 5 writes for every module of the
# compiler proper must be identical to stage 4's.  The stages before do not
# agree yet.  Stage 3 differs from stage 2 because stage 1's shims give other
# FastString uniques, and stage 4 differs from stage 3 in at most two modules
# (an SRT pair in CoreUtils and an uninitialised word in Pretty).
{
  lib,
  runCommand,
  stage4,
  stage5,
  chainMeta,
}:

runCommand "ghc-6.2.2-fixpoint"
  {
    __structuredAttrs = true;
    strictDeps = true;

    meta = chainMeta // {
      description = "Fixed-point check of the GHC 6.2.2 bootstrap: stage 5's C output against stage 4's";
      license = lib.licenses.bsd3;
    };
  }
  ''
    diff -rq --exclude='*.hi' ${stage4.hc}/stage4 ${stage5}/stage5
    touch "$out"
  ''
