{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  ruby,
  bundlerEnv,
  udevCheckHook,
}:
let

  # To create Gemfile.lock and gemset.nix
  # > NIX_CFLAGS_COMPILE="-Wno-error=format-security" nix-shell -p bundix bundler zlib
  # > bundle install
  # > bundix
  gems = bundlerEnv {
    name = "polar-env";
    inherit ruby;
    gemdir = ./.;
  };

in
stdenv.mkDerivation {

  pname = "polar";
  # The package has no releases so let's use the latest commit
  version = "0-unstable-2026-06-25";

  src = fetchFromGitHub {
    owner = "cmaion";
    repo = "polar";
    rev = "f5adbd57fa74dc808999b1589237258d6cf10558";
    sha256 = "sha256-ileJGlnphUBBShyHXLR5gMAPnTqQ8GCBYFzxyPhX5qM=";
  };

  prePatch = ''
    for script in polar_*
    do
      substituteInPlace $script --replace "#{File.dirname(__FILE__)}/lib" "$out/lib/polar"
    done
  '';
  buildInputs = [
    bashNonInteractive
    gems
    ruby
  ];

  nativeBuildInputs = [
    udevCheckHook
  ];

  strictDeps = true;

  doInstallCheck = true;

  # See: https://wiki.nixos.org/wiki/Packaging/Ruby
  #
  # Put library content under lib/polar and the raw scripts under share/polar.
  # Then, wrap the scripts so that they use the correct ruby environment and put
  # these wrapped executables under bin.
  installPhase = ''
        install -Dm644 -t $out/etc/udev/rules.d ./pkg/99-polar.rules
        mkdir -p $out/{bin,lib/polar,share/polar}
        cp -r lib/* $out/lib/polar/
        for script in ./polar_*
        do
          raw="$out/share/polar/$script"
          bin="$out/bin/$script"
          cp "$script" "$raw"
          cat > $bin <<EOF
    #!/bin/sh -e
    exec ${gems}/bin/bundle exec ${ruby}/bin/ruby "$raw" "\$@"
    EOF
          chmod +x $bin
        done
  '';

  __structuredAttrs = true;

  meta = {
    description = "Command-line tools to interact with Polar watches";
    longDescription = ''
      A set of command line tools written in Ruby to interact with Polar watches
      and decode raw data files.

      Udev rules can be added as:

        services.udev.packages = [ pkgs.polar ]
    '';
    homepage = "https://github.com/cmaion/polar";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ jluttine ];
    platforms = lib.platforms.linux;
  };
}
