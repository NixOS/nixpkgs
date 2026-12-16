{
  go,
  cacert,
  gitMinimal,
  lib,
  stdenv,
}:

lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;

  extendDrvArgs =
    finalAttrs:
    {
      hash,

      # The go.sum file to track which can cause rebuilds.
      goSum ? null,

      name ?
        let
          inherit (finalAttrs)
            pname
            version
            goSum
            ;
        in
        if pname == null || version == null then
          throw "fetchGoModules requires either a `name`, or both `pname` and `version`"
        else if goSum == null then
          "${pname}-${version}-go-modules"
        else
          # If "goSum" is supplied then it can cause the vendor directory to rebuild.
          # Attach the hash name of the "go.sum" file so we can rebuild when it changes.
          "${pname}-${version}-go-modules-${(lib.removeSuffix "-go.sum" (lib.removePrefix "${builtins.storeDir}/" goSum))}",

      # Directory to the `go.mod` and `go.sum` relative to the `src`.
      modRoot ? "./",

      # Whether to delete the vendor folder supplied with the source.
      deleteVendor ? false,

      # Whether to fetch (go mod download) and proxy the vendor directory.
      proxyVendor ? false,

      nativeBuildInputs ? [ ],

      ...
    }@args:
    {
      inherit
        name
        goSum
        modRoot
        deleteVendor
        proxyVendor
        ;

      strictDeps = true;
      __structuredAttrs = true;

      nativeBuildInputs = nativeBuildInputs ++ [
        go
        gitMinimal
        cacert
      ];

      impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [
        "GIT_PROXY_COMMAND"
        "SOCKS_SERVER"
        "GOPROXY"
        "GOPRIVATE"
      ];

      configurePhase =
        args.configurePhase or ''
          runHook preConfigure
          export GOCACHE=$TMPDIR/go-cache
          export GOPATH="$TMPDIR/go"
          cd "$modRoot"
          runHook postConfigure
        '';

      buildPhase =
        args.buildPhase or (
          ''
            runHook preBuild
          ''
          + lib.optionalString finalAttrs.deleteVendor ''
            if [ ! -d vendor ]; then
              echo "vendor folder does not exist, 'deleteVendor' is not needed"
              exit 10
            else
              rm -rf vendor
            fi
          ''
          + ''
            if [ -d vendor ]; then
              echo "vendor folder exists, please set 'vendorHash = null;' in your expression"
              exit 10
            fi

            export GIT_SSL_CAINFO=$NIX_SSL_CERT_FILE
            ${
              if finalAttrs.proxyVendor then
                ''
                  mkdir -p "$GOPATH/pkg/mod/cache/download"
                  go mod download
                ''
              else
                ''
                  if (( "''${NIX_DEBUG:-0}" >= 1 )); then
                    goModVendorFlags+=(-v)
                  fi
                  go mod vendor "''${goModVendorFlags[@]}"
                ''
            }

            mkdir -p vendor

            runHook postBuild
          ''
        );

      installPhase =
        args.installPhase or ''
          runHook preInstall

          ${
            if finalAttrs.proxyVendor then
              ''
                rm -rf "$GOPATH/pkg/mod/cache/download/sumdb"
                cp -r --reflink=auto "$GOPATH/pkg/mod/cache/download" $out
              ''
            else
              ''
                cp -r --reflink=auto vendor $out
              ''
          }

          if ! [ "$(ls -A $out)" ]; then
            echo "vendor folder is empty, please set 'vendorHash = null;' in your expression"
            exit 10
          fi

          runHook postInstall
        '';

      dontFixup = true;

      outputHashMode = "recursive";
      outputHash =
        let
          inherit (finalAttrs) hash;
        in
        if hash == "" then lib.fakeHash else hash;
    };
}
