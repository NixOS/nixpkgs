{
  godot3,
  callPackage,
  mkNugetDeps,
  mono,
  dotnet-sdk,
  scons,
  python311Packages,
}:

(godot3.override {
  scons = scons.override {
    python3Packages = python311Packages;
  };
}).overrideAttrs
  (
    self: base: {
      pname = "godot3-mono";

      godotBuildDescription = "mono build";

      nativeBuildInputs = base.nativeBuildInputs ++ [
        mono
        dotnet-sdk
      ];

      glue = callPackage ./glue.nix { };

      buildInputs = base.buildInputs ++ [
        (mkNugetDeps {
          name = "deps";
          sourceFile = ./deps.json;
        })
      ];

      sconsFlags = base.sconsFlags ++ [
        "module_mono_enabled=true"
        "mono_prefix=${mono}"
      ];

      postConfigure = ''
        echo "Setting up buildhome."
        mkdir buildhome
        export HOME="$PWD"/buildhome

        echo "Overlaying godot glue."
        cp -R --no-preserve=mode "$glue"/. .
      '';

      installedGodotShortcutFileName = "org.godotengine.GodotMono3.desktop";
      installedGodotShortcutDisplayName = "Godot Engine (Mono) 3";

      passthru = {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
        inherit (base.passthru) updateScript;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        inherit (base.passthru) updateScript;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        make-deps = callPackage ./make-deps.nix { };
      };
    }
  )
