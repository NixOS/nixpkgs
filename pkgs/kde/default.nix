{
  config,
  lib,
  generateSplicesForMkScope,
  makeScopeWithSplicing',
  fetchurl,
  qt6Packages,
  cmark,
  taglib,
  wayland-protocols,
  wayland,
  zxing-cpp,
}:
let
  allPackages =
    self:
    let
      frameworks = import ./frameworks { inherit (self) callPackage; };
      gear = import ./gear { inherit (self) callPackage; };
      plasma = import ./plasma { inherit (self) callPackage; };

      sets = [
        "frameworks"
        "gear"
        "plasma"
      ];

      loadUrls = set: lib.importJSON (./generated/sources + "/${set}.json");
      allUrls = lib.attrsets.mergeAttrsList (map loadUrls sets);

      sources = lib.mapAttrs (
        _: v:
        (fetchurl {
          inherit (v) url hash;
        })
        // {
          inherit (v) version;
        }
      ) allUrls;
    in
    (
      qt6Packages
      // frameworks
      // gear
      // plasma
      // {
        # Aliases to simplify test-building entire package sets
        inherit
          sources
          frameworks
          gear
          plasma
          ;

        mkKdeDerivation = self.callPackage (import ./lib/mk-kde-derivation.nix self) { };

        # THIRD PARTY
        inherit
          cmark
          taglib
          wayland
          wayland-protocols
          zxing-cpp
          ;

        # Alias to match metadata
        kquickimageeditor = self.kquickimageedit;

        selenium-webdriver-at-spi = null; # Used for integration tests that we don't run, stub

        alpaka = self.callPackage ./misc/alpaka { };
        cxx-rust-cssparser = self.callPackage ./misc/cxx-rust-cssparser { };
        dragon-media-backend = self.callPackage ./misc/dragon-media-backend { };
        glaxnimate = self.callPackage ./misc/glaxnimate { };
        kdiagram = self.callPackage ./misc/kdiagram { };
        kdevelop-pg-qt = self.callPackage ./misc/kdevelop-pg-qt { };
        kdsoap-ws-discovery-client = self.callPackage ./misc/kdsoap-ws-discovery-client { };
        kirigami-addons = self.callPackage ./misc/kirigami-addons { };
        kirigami-app-components = self.callPackage ./misc/kirigami-app-components { };
        kio-extras-kf5 = self.callPackage ./misc/kio-extras-kf5 { };
        kio-fuse = self.callPackage ./misc/kio-fuse { };
        kio-s3 = self.callPackage ./misc/kio-s3 { };
        kio-snapshot = self.callPackage ./misc/kio-snapshot { };
        klevernotes = self.callPackage ./misc/klevernotes { };
        ktextaddons = self.callPackage ./misc/ktextaddons { };
        marknote = self.callPackage ./misc/marknote { };
        mpvqt = self.callPackage ./misc/mpvqt { };
        phonon = self.callPackage ./misc/phonon { };
        phonon-vlc = self.callPackage ./misc/phonon-vlc { };
        plasma-pass = self.callPackage ./misc/plasma-pass { };
        plasma-wayland-protocols = self.callPackage ./misc/plasma-wayland-protocols { };
        polkit-qt-1 = self.callPackage ./misc/polkit-qt-1 { };
        pulseaudio-qt = self.callPackage ./misc/pulseaudio-qt { };
        qrtfreader = self.callPackage ./misc/qrtfreader { };

        aeroshell-kwin-components = self.callPackage ./third-party/aeroshell-kwin-components { };
        aeroshell-uac-polkit-agent = self.callPackage ./third-party/aeroshell-uac-polkit-agent { };
        aerothemeplasma = self.callPackage ./third-party/aerothemeplasma { };
        aerothemeplasma-icons = self.callPackage ./third-party/aerothemeplasma-icons { };
        aerothemeplasma-libplasma = self.callPackage ./third-party/aerothemeplasma-libplasma { };
        aerothemeplasma-sounds = self.callPackage ./third-party/aerothemeplasma-sounds { };

        # Evaluators otherwise recurse through a second KDE package set, so hide the forked scope
        aerothemeplasmaPackages = lib.dontRecurseIntoAttrs (
          self.overrideScope (
            _: _: {
              libplasma = self.aerothemeplasma-libplasma;
            }
          )
        );
        applet-window-buttons6 = self.callPackage ./third-party/applet-window-buttons6 { };
        dynamic-workspaces = self.callPackage ./third-party/dynamic-workspaces { };
        karousel = self.callPackage ./third-party/karousel { };
        koi = self.callPackage ./third-party/koi { };
        krohnkite = self.callPackage ./third-party/krohnkite { };
        kzones = self.callPackage ./third-party/kzones { };
        smod = self.callPackage ./third-party/smod { };
        wallpaper-engine-plugin = self.callPackage ./third-party/wallpaper-engine-plugin { };
      }
      // (lib.optionalAttrs config.allowAliases {
        kgamma = throw "kdePackages.kgamma was removed as it only worked in the X11 session, which is EOL upstream";
        kwin-x11 = throw "kdePackages.kwin-x11 was removed as it is EOL upstream";
        wacomtablet = throw "kdePackages.wacomtablet was removed as it only worked in the X11 session, which is EOL upstream";
      })
    );
  scope = makeScopeWithSplicing' {
    otherSplices = generateSplicesForMkScope "kdePackages";
    f = allPackages;
  };
in
scope
// {
  aerothemeplasma = scope.aerothemeplasmaPackages.aerothemeplasma;
}
