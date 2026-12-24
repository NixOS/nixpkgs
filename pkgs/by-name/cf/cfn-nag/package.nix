{
  lib,
  bundlerEnv,
  bundlerUpdateScript,
  ruby_3_4,
}:

bundlerEnv {
  pname = "cfn-nag";

  ruby = ruby_3_4;
  gemdir = ./.;

  passthru.updateScript = bundlerUpdateScript "cfn-nag";

  meta = {
    description = "Linting tool for CloudFormation templates";
    homepage = "https://github.com/stelligent/cfn_nag";
    mainProgram = "cfn_nag";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      mathstlouis
    ];
    platforms = lib.platforms.unix;
  };
}
