{
  lib,
  php,
  runCommand,
  stdenv,
  stdenvAdapters,
}:

let
  runTest =
    name: body:
    runCommand name { } ''
      testFailed=
      checking() {
        echo -n "Checking $1... " > /dev/stderr
      }
      ok() {
        echo ok > /dev/stderr
      }
      nok() {
        echo fail > /dev/stderr
        testFailed=1
      }

      ${body}

      if test -n "$testFailed"; then
        exit 1
      fi

      touch $out
    '';

  check = cond: if cond then "ok" else "nok";
in
{
  withExtensions-enables-previously-disabled-extensions = runTest "php-test-withExtensions-enables-previously-disabled-extensions" ''
    php="${php}"

    checking "that imagick is not present by default"
    $php/bin/php -r 'exit(extension_loaded("imagick") ? 1 : 0);' && ok || nok

    phpWithImagick="${php.withExtensions ({ all, ... }: [ all.imagick ])}"
    checking "that imagick extension is present when enabled"
    $phpWithImagick/bin/php -r 'exit(extension_loaded("imagick") ? 0 : 1);' && ok || nok
  '';

  # Regression test for https://github.com/NixOS/nixpkgs/pull/610186:
  # PECL extensions used to lose their `internalDeps` and `peclDeps`, so
  # `withExtensions` didn't load the extensions they depend on.
  withExtensions-loads-extension-dependencies = runTest "php-test-withExtensions-loads-extension-dependencies" ''
    phpWithRedis="${php.withExtensions ({ all, ... }: [ all.redis ])}"
    checking "that redis extension is present when enabled without its session dependency"
    $phpWithRedis/bin/php -r 'exit(extension_loaded("redis") ? 0 : 1);' && ok || nok
  '';

  overrideAttrs-preserves-enabled-extensions =
    let
      customPhp = (php.withExtensions ({ all, ... }: [ all.imagick ])).overrideAttrs (attrs: {
        postInstall = attrs.postInstall or "" + ''
          touch "$out/oApee-was-here"
        '';
      });
    in
    runTest "php-test-overrideAttrs-preserves-enabled-extensions" ''
      php="${customPhp}"
      phpUnwrapped="${customPhp.unwrapped}"

      checking "if overrides took hold"
      test -f "$phpUnwrapped/oApee-was-here" && ok || nok

      checking "if imagick extension is still present"
      $php/bin/php -r 'exit(extension_loaded("imagick") ? 0 : 1);' && ok || nok

      checking "if imagick extension is linked against the overridden PHP"
      echo $php
      $php/bin/php -r 'exit(extension_loaded("imagick") ? 0 : 1);' && ok || nok
    '';

  unwrapped-overrideAttrs-stacks =
    let
      customPhp = lib.pipe php.unwrapped [
        (
          pkg:
          pkg.overrideAttrs (attrs: {
            postInstall = attrs.postInstall or "" + ''
              touch "$out/oAs-first"
            '';
          })
        )

        (
          pkg:
          pkg.overrideAttrs (attrs: {
            postInstall = attrs.postInstall or "" + ''
              touch "$out/oAs-second"
            '';
          })
        )
      ];
    in
    runTest "php-test-unwrapped-overrideAttrs-stacks" ''
      checking "if first override remained"
      ${check (builtins.match ".*oAs-first.*" customPhp.postInstall != null)}

      checking "if second override is there"
      ${check (builtins.match ".*oAs-second.*" customPhp.postInstall != null)}
    '';

  # Regression test for https://github.com/NixOS/nixpkgs/issues/509863:
  # wrapping php's stdenv with an adapter that uses `extendMkDerivationArgs`
  # (e.g. `keepDebugInfo`) used to trigger an infinite recursion via the
  # custom `passthru.overrideAttrs` defined for unwrapped php. Forcing the
  # derivation here would stack-overflow before the fix; checking
  # `dontStrip` also confirms the adapter actually applied.
  stdenvAdapter-keepDebugInfo-does-not-recurse =
    let
      customPhp = php.override {
        stdenv = stdenvAdapters.keepDebugInfo stdenv;
      };
    in
    runTest "php-test-stdenvAdapter-keepDebugInfo-does-not-recurse" ''
      checking "if the override evaluates without infinite recursion"
      ${check (builtins.isString customPhp.unwrapped.drvPath)}

      checking "if keepDebugInfo's dontStrip propagated to the unwrapped derivation"
      ${check (customPhp.unwrapped.dontStrip or false)}
    '';

  wrapped-overrideAttrs-stacks =
    let
      customPhp = lib.pipe php [
        (
          pkg:
          pkg.overrideAttrs (attrs: {
            postInstall = attrs.postInstall or "" + ''
              touch "$out/oAs-first"
            '';
          })
        )

        (
          pkg:
          pkg.overrideAttrs (attrs: {
            postInstall = attrs.postInstall or "" + ''
              touch "$out/oAs-second"
            '';
          })
        )
      ];
    in
    runTest "php-test-wrapped-overrideAttrs-stacks" ''
      checking "if first override remained"
      ${check (builtins.match ".*oAs-first.*" customPhp.unwrapped.postInstall != null)}

      checking "if second override is there"
      ${check (builtins.match ".*oAs-second.*" customPhp.unwrapped.postInstall != null)}
    '';

  buildComposerProject2-hooks-and-layout =
    let
      composerJson = builtins.toJSON {
        name = "test/app";
        description = "Offline test package for buildComposerProject2";
        license = "MIT";
        config = {
          vendor-dir = "lib/vendor";
        };
        autoload = {
          "psr-4" = {
            "TestApp\\" = "src/";
          };
        };
        extra = {
          installer-paths = {
            "web/modules/contrib/{$name}/" = [ "type:drupal-module" ];
            "plugins/{$vendor}/{$name}/" = [ "type:custom-plugin" ];
          };
        };
        bin = [
          "bin/tool"
          "bin/combat"
          "bin/tool.bat"
          "bin/TOOL.BAT"
        ];
      };

      src = runCommand "test-composer-app-src" { } ''
        mkdir -p $out/bin $out/src $out/web/modules/contrib
        cat > $out/composer.json <<'EOF'
        ${composerJson}
        EOF
        cat > $out/src/Hello.php <<'EOF'
        <?php
        namespace TestApp;
        class Hello {
            public static function greet(): string { return "hello"; }
        }
        EOF
        cat > $out/bin/tool <<'EOF'
        #!/usr/bin/env php
        <?php echo "tool\n";
        EOF
        cat > $out/bin/combat <<'EOF'
        #!/usr/bin/env php
        <?php
        require __DIR__ . '/../lib/vendor/autoload.php';
        echo TestApp\Hello::greet() . "\n";
        EOF
        touch $out/bin/tool.bat $out/bin/TOOL.BAT $out/web/modules/contrib/.gitkeep
        chmod +x $out/bin/tool $out/bin/combat
      '';

      fakeVendor = runCommand "test-composer-app-vendor" { } ''
        mkdir -p $out/lib/vendor/acme/pkg/.git $out/web/modules/contrib/mod1/.git $out/plugins/acme/p1
        cp ${src}/composer.json $out/composer.json
        echo 'ref: refs/heads/main' > $out/lib/vendor/acme/pkg/.git/HEAD
        echo 'ref: refs/heads/main' > $out/web/modules/contrib/mod1/.git/HEAD
        echo '<?php' > $out/lib/vendor/acme/pkg/pkg.php
        echo '<?php' > $out/web/modules/contrib/mod1/mod1.php
        echo '<?php' > $out/plugins/acme/p1/p1.php
      '';

      app = php.buildComposerProject2 {
        pname = "test-composer-app";
        version = "1.0.0";
        inherit src;
        composerVendor = fakeVendor;
        composerFlags = [ "--optimize" ];
      };
    in
    runTest "php-test-buildComposerProject2-hooks-and-layout" ''
      app="${app}"
      share="$app/share/php/test-composer-app"

      checking "that non-bat binaries including combat are installed"
      test -x "$app/bin/tool" && test -x "$app/bin/combat" && ok || nok

      checking "that .bat and .BAT binaries are excluded"
      test ! -e "$app/bin/tool.bat" && test ! -e "$app/bin/TOOL.BAT" && ok || nok

      checking "that nested vendor-dir autoloader was dumped and works"
      test -f "$share/lib/vendor/autoload.php" && test "$("$app/bin/combat")" = "hello" && ok || nok

      checking "that user composerFlags (--optimize) populated the classmap"
      grep -q 'TestApp\\\\Hello' "$share/lib/vendor/composer/autoload_classmap.php" && ok || nok

      checking "that installer-paths restored without nesting existing directories"
      test -f "$share/web/modules/contrib/mod1/mod1.php" \
        && test -f "$share/web/modules/contrib/.gitkeep" \
        && test ! -e "$share/web/modules/contrib/contrib" \
        && test -f "$share/plugins/acme/p1/p1.php" && ok || nok

      checking "that .git metadata is stripped from vendor and installer-paths"
      test -f "$share/lib/vendor/acme/pkg/pkg.php" \
        && test ! -e "$share/lib/vendor/acme/pkg/.git" \
        && test ! -e "$share/web/modules/contrib/mod1/.git" && ok || nok

      checking "that __structuredAttrs is enabled by default on v2 builders"
      ${check (app.__structuredAttrs && php.packages.php-codesniffer.composerVendor.__structuredAttrs)}
    '';

  buildComposerProject2-string-bin =
    let
      composerJson = builtins.toJSON {
        name = "test/string-bin";
        description = "Offline test package for string bin in composer.json";
        license = "MIT";
        bin = "bin/single-tool";
      };

      src = runCommand "test-string-bin-src" { } ''
        mkdir -p $out/bin
        cat > $out/composer.json <<'EOF'
        ${composerJson}
        EOF
        cat > $out/bin/single-tool <<'EOF'
        #!/usr/bin/env php
        <?php echo "single-tool\n";
        EOF
        chmod +x $out/bin/single-tool
      '';

      fakeVendor = runCommand "test-string-bin-vendor" { } ''
        mkdir -p $out/vendor
        cp ${src}/composer.json $out/composer.json
      '';

      app = php.buildComposerProject2 {
        pname = "test-string-bin";
        version = "1.0.0";
        inherit src;
        composerVendor = fakeVendor;
      };
    in
    runTest "php-test-buildComposerProject2-string-bin" ''
      app="${app}"

      checking "that a string bin entry in composer.json is installed and runnable"
      test -x "$app/bin/single-tool" && test "$("$app/bin/single-tool")" = "single-tool" && ok || nok
    '';

  builders-overrideAttrs-propagation =
    let
      composerOverridden = php.packages.composer.overrideAttrs {
        composerNoDev = false;
        composerFlags = [ "--ignore-platform-reqs" ];
        sourceRoot = "source/sub";
      };

      vendorOverridden = php.packages.composer.composerVendor.overrideAttrs {
        __intentionallyOverridingVersion = true;
        version = "9.9.9";
        vendorHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
      };

      peclExt = php.buildPecl {
        pname = "example";
        version = "1.0.0";
        hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
      };

      peclOverridden = peclExt.overrideAttrs {
        __intentionallyOverridingVersion = true;
        version = "2.0.0";
      };
    in
    runTest "php-test-builders-overrideAttrs-propagation" ''
      checking "that composerNoDev propagates to composerVendor"
      ${check (composerOverridden.composerVendor.composerNoDev == false)}

      checking "that composerFlags propagates to composerVendor"
      ${check (composerOverridden.composerVendor.composerFlags == [ "--ignore-platform-reqs" ])}

      checking "that sourceRoot propagates to composerVendor"
      ${check (composerOverridden.composerVendor.sourceRoot == "source/sub")}

      checking "that mkComposerVendor overrideAttrs updates name and outputHash"
      ${check (
        vendorOverridden.name == "composer-composer-vendor-9.9.9"
        && vendorOverridden.outputHash == "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
        && vendorOverridden.outputHashAlgo == null
      )}

      checking "that buildPecl excludes hash from drv attrs and updates url on overrideAttrs"
      ${check (
        !(peclExt ? hash)
        && peclOverridden.name == "php-example-2.0.0"
        && builtins.elem "https://pecl.php.net/get/example-2.0.0.tgz" peclOverridden.src.urls
      )}
    '';
}
