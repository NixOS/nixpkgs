{
  lib,
  newScope,
  stdenv,
  makeWrapper,
  jpm,
  janet,
}:

lib.makeScope newScope (
  self:
  let
    withPackages =
      packagesFn:
      let
        janet = self.janet;
        packages = packagesFn self;
        paths = map (p: "${p}/lib/janet") packages ++ [ "${janet}/lib/janet" ];
        janetPath = lib.concatStringsSep ":" paths;
      in
      stdenv.mkDerivation {
        pname = "${janet.pname}-with-packages";
        version = janet.version;
        nativeBuildInputs = [ makeWrapper ];
        dontUnpack = true;
        installPhase = ''
          runHook preInstall

          mkdir -p $out/bin
          for bin in ${janet}/bin/*; do
            [ -e "$bin" ] || continue
            makeWrapper "$bin" "$out/bin/$(basename "$bin")" \
              --prefix JANET_PATH : "${janetPath}"
          done

          for pkg in ${lib.escapeShellArgs packages}; do
            for bin in "$pkg/lib/janet/bin/"*; do
              [ -e "$bin" ] || continue
              destination="$out/bin/$(basename "$bin")"
              if [[ -e "$destination" || -L "$destination" ]]; then
                echo "Conflicting Janet executable: $bin and $destination" >&2
                exit 1
              fi
              makeWrapper "$bin" "$destination" \
                --prefix JANET_PATH : "${janetPath}"
            done
          done

          runHook postInstall
        '';
        passthru = { inherit packages; };
        meta = janet.meta // {
          description = "Janet programming language with additional packages";
        };
      };
  in
  {
    inherit janet jpm withPackages;

    janetHooks = self.callPackage ./hooks { };

    buildJanetBundle = self.callPackage ./bundle.nix { };

    spork = self.callPackage ./spork.nix { };
  }
)
