{ runCommand, lib }:

runCommand "openbsd-compat"
  {
    include = ./include;

    meta = {
      description = "Compatibility headers for building OpenBSD software on Linux";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
      maintainers = with lib.maintainers; [ artemist ];
    };
  }
  ''
    mkdir -p $out
    cp -R $include $out/include
  ''
