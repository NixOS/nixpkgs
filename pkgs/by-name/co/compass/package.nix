{
  lib,
  bundlerEnv,
  bundlerUpdateScript,
  ruby_3_4,
}:

bundlerEnv {
  pname = "compass";

  ruby = ruby_3_4;
  gemdir = ./.;

  passthru.updateScript = bundlerUpdateScript "compass";

  meta = {
    description = "Stylesheet Authoring Environment that makes your website design simpler to implement and easier to maintain";
    homepage = "https://github.com/Compass/compass";
    license = with lib.licenses; mit;
    maintainers = with lib.maintainers; [
      nicknovitski
    ];
    mainProgram = "compass";
    platforms = lib.platforms.unix;
  };
}
