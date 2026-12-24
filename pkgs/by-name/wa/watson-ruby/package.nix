{
  lib,
  stdenv,
  bundlerEnv,
  ruby_3_4,
  bundlerUpdateScript,
}:

stdenv.mkDerivation rec {
  pname = "watson-ruby";
  version = (import ./gemset.nix).watson-ruby.version;

  dontUnpack = true;

  installPhase =
    let
      env = bundlerEnv {
        name = "watson-ruby-gems-${version}";
        ruby = ruby_3_4;
        # expects Gemfile, Gemfile.lock and gemset.nix in the same directory
        gemdir = ./.;
      };
    in
    ''
      mkdir -p $out/bin
      ln -s ${env}/bin/watson $out/bin/watson
    '';

  passthru.updateScript = bundlerUpdateScript "watson-ruby";

  meta = {
    description = "Inline issue manager";
    homepage = "https://goosecode.com/watson/";
    license = with lib.licenses; mit;
    maintainers = with lib.maintainers; [
      robertodr
      nicknovitski
    ];
    mainProgram = "watson";
    platforms = lib.platforms.unix;
  };
}
