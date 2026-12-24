{
  bundlerEnv,
  lib,
  ruby_3_4,
}:

bundlerEnv {
  ruby = ruby_3_4;
  pname = "foreman";
  gemdir = ./.;

  meta = {
    description = "Process manager for applications with multiple components";
    homepage = "https://github.com/ddollar/foreman";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ zimbatm ];
    platforms = ruby_3_4.meta.platforms;
    mainProgram = "foreman";
  };
}
