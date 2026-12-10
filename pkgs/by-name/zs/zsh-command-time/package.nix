{
  lib,
  stdenv,
  fetchFromGitHub,
}:

# To make use of this plugin, need to add
#   programs.zsh.interactiveShellInit = ''
#     source ${pkgs.zsh-command-time}/share/zsh/plugins/command-time/command-time.plugin.zsh
#     ZSH_COMMAND_TIME_COLOR="yellow"
#     ZSH_COMMAND_TIME_MIN_SECONDS=3
#   '';

stdenv.mkDerivation {
  version = "2026-02-23";
  pname = "zsh-command-time";

  src = fetchFromGitHub {
    owner = "popstas";
    repo = "zsh-command-time";
    rev = "f163ac1d41f8645d1d055393e52692e2ee185e5f";
    hash = "sha256-6Dy5uCzLgBJZIepFvylPhsaK4URinAwbJW7XmSBGj7M=";
  };

  strictDeps = true;
  dontUnpack = true;

  installPhase = ''
    install -Dm0444 $src/command-time.plugin.zsh --target-directory=$out/share/zsh/plugins/command-time
  '';

  meta = {
    description = "Plugin that output time: xx after long commands";
    homepage = "https://github.com/popstas/zsh-command-time";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ lassulus ];
  };
}
