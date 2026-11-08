{
  __splicedPackages,
  callPackage,
  config,
  db,
  lib,
  makeScopeWithSplicing',
  pythonPackagesExtensions,
  stdenv,
}@args:

(
  let

    # Common passthru for all Python interpreters.
    passthruFun = import ./passthrufun.nix args;

    sources = {
      python314 = {
        sourceVersion = {
          major = "3";
          minor = "14";
          patch = "10";
          suffix = "";
        };
        hash = "sha256-3kFKVxGavvUnhNiZPjQdU67WNfwrBcJgfZ+YosW3IDI=";
      };
    };

  in
  {

    python311 = callPackage ./cpython {
      self = __splicedPackages.python311;
      sourceVersion = {
        major = "3";
        minor = "11";
        patch = "18";
        suffix = "";
      };
      hash = "sha256-kSDgplOGj242mNNs3ZnlpYkD7JRp5EjyHZj3sW2PopA=";
      inherit passthruFun;
    };

    python312 = callPackage ./cpython {
      self = __splicedPackages.python312;
      sourceVersion = {
        major = "3";
        minor = "12";
        patch = "16";
        suffix = "";
      };
      hash = "sha256-tXlpFdxF/3Rc+06ZCn58k9b1RjKKECzjFEjWnrw3V1w=";
      inherit passthruFun;
    };

    python313 = callPackage ./cpython {
      self = __splicedPackages.python313;
      sourceVersion = {
        major = "3";
        minor = "13";
        patch = "18";
        suffix = "";
      };
      hash = "sha256-q7AQLm1K4CdQm8uCMn2d2FUVtEo7qK1TjPxemEcCn2g=";
      inherit passthruFun;
    };

    python314 = callPackage ./cpython (
      {
        self = __splicedPackages.python314;
        inherit passthruFun;
      }
      // sources.python314
    );

    python315 = callPackage ./cpython {
      self = __splicedPackages.python315;
      sourceVersion = {
        major = "3";
        minor = "15";
        patch = "2";
        suffix = "";
      };
      hash = "sha256-i1U20oAULs9s3+FdEqIbocZeMAu/eyio0M24SVdXl94=";
      inherit passthruFun;
    };

    python316 = callPackage ./cpython {
      self = __splicedPackages.python316;
      sourceVersion = {
        major = "3";
        minor = "16";
        patch = "0";
        suffix = "a1";
      };
      hash = "sha256-3KqQKUNrcj4zQSxoyhfwEwvnMFjkejp8BJy4zfYDTuk=";
      inherit passthruFun;
    };

    # Minimal versions of Python (built without optional dependencies)
    python3Minimal =
      (callPackage ./cpython (
        {
          self = __splicedPackages.python3Minimal;
          inherit passthruFun;
          pythonAttr = "python3Minimal";
          # strip down that python version as much as possible
          withMinimalDeps = true;
        }
        // sources.python314
      )).overrideAttrs
        (old: {
          # TODO(@Artturin): Add this to the main cpython expr
          strictDeps = true;
          pname = "python3-minimal";
        });

    pypy27 = callPackage ./pypy {
      self = __splicedPackages.pypy27;
      sourceVersion = {
        major = "8";
        minor = "1";
        patch = "1";
      };

      hash = "sha256-a+eT20sql+G2qkQP5lX1J/eL0rl31TxNRihov+Y0Geg=";
      pythonVersion = "2.7";
      db = db.override { dbmSupport = !stdenv.hostPlatform.isDarwin; };
      python = __splicedPackages.pythonInterpreters.pypy27_prebuilt;
      inherit passthruFun;
    };

    pypy312 = callPackage ./pypy {
      self = __splicedPackages.pypy312;
      sourceVersion = {
        major = "8";
        minor = "1";
        patch = "1";
      };

      hash = "sha256-4qtsGiAcxpz7ipzJfAEYNYGI96E9uYxkOEpQZxJWThg=";
      pythonVersion = "3.12";
      db = db.override { dbmSupport = !stdenv.hostPlatform.isDarwin; };
      python = __splicedPackages.pypy27;
      inherit passthruFun;
    };

    pypy27_prebuilt = callPackage ./pypy/prebuilt_2_7.nix {
      # Not included at top-level
      self = __splicedPackages.pythonInterpreters.pypy27_prebuilt;
      sourceVersion = {
        major = "8";
        minor = "1";
        patch = "1";
      };

      hash =
        {
          aarch64-linux = "sha256-pbkSjfuDqgCMAu/CqjTyGFKGZE8Etcd4CwHXt2OPS7c=";
          x86_64-linux = "sha256-f1tOiI2na99MDk0TpruXhlCy1HvXFciccudJKAi6WBI=";
          aarch64-darwin = "sha256-YnM5yMVIQpkEAKAjOw2Eg6obmdZXKtN/j3JNN4CKjqU=";
        }
        .${stdenv.system};
      pythonVersion = "2.7";
      inherit passthruFun;
    };

    pypy312_prebuilt = callPackage ./pypy/prebuilt.nix {
      # Not included at top-level
      self = __splicedPackages.pythonInterpreters.pypy312_prebuilt;
      sourceVersion = {
        major = "8";
        minor = "1";
        patch = "1";
      };
      hash =
        {
          aarch64-linux = "sha256-8YQcEmzGxV6sUoMsWcVK/WKWD4Zy/HoluHLuF1b99dc=";
          x86_64-linux = "sha256-Gch32K/N8VvXoFy3V+16iteKL5dMu++ULD/HschYa5k=";
          aarch64-darwin = "sha256-THNrnR5yCE2izL0sK8k0yAjUCWj+9572Y49KpSRyrN0=";
        }
        .${stdenv.system};
      pythonVersion = "3.12";
      inherit passthruFun;
    };
  }
  // lib.optionalAttrs config.allowAliases {
    pypy39_prebuilt = throw "pypy 3.9 has been removed, use a later version instead"; # Added 2025-01-03
    pypy310_prebuilt = throw "pypy 3.10 has been removed, use a later version instead"; # Added 2026-12-29
    pypy311_prebuilt = throw "pypy 3.11 has been removed, use a later version instead"; # Added 2026-12-29
  }
)
