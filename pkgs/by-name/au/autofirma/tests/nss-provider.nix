{
  runCommand,
  autofirmaJars,
  jdk17,
  nss_latest,
  coreutils,
  gnugrep,
}:

runCommand "autofirma-nss-provider-test"
  {
    nativeBuildInputs = [
      jdk17
      nss_latest.tools
      coreutils
      gnugrep
    ];
  }
  ''
      set -euo pipefail
      work="$(mktemp -d)"
      cd "$work"
      mkdir -p home tmp "$work/classes" "$work/db"
      chmod 700 home tmp "$work/db"

      if [ -s ${autofirmaJars}/lib/Autofirma/autofirma.jar ]; then
        echo "[PASS] packaged AutoFirma JAR present (not used for provider signing)"
      else
        echo "[FAIL] packaged AutoFirma JAR missing"
        exit 1
      fi

      test_pass="provider-test-passphrase"
      printf '%s\n' "$test_pass" > "$work/pass.txt"
      chmod 600 "$work/pass.txt"
      head -c 4096 /dev/urandom > "$work/noise.bin"

      ${nss_latest.tools}/bin/certutil -N -d "sql:$work/db" -f "$work/pass.txt" </dev/null
      ${nss_latest.tools}/bin/certutil -S -x -n probe-signer -s "CN=AutoFirma NSS Provider Test" \
        -t "u,u,u" -m 1 -v 12 -k rsa -g 2048 -Z SHA256 -z "$work/noise.bin" \
        -d "sql:$work/db" -f "$work/pass.txt" </dev/null
      if [ -s "$work/db/cert9.db" ] && [ -s "$work/db/key4.db" ]; then
        echo "[PASS] T23 throwaway SQL NSS key/cert fixture created with alias probe-signer"
      else
        echo "[FAIL] T23 SQL NSS fixture missing"
        exit 1
      fi

      single_quote="'"
      cat > "$work/loader.cfg" <<EOF
    name=NSSCrypto-AFirmaProviderTest
    library=${nss_latest}/lib/libsoftokn3.so
    attributes=compatibility
    slot=2
    showInfo=false
    allowSingleThreadedModules=true
    nssArgs="configdir='sql:$work/db' certPrefix=$single_quote$single_quote keyPrefix=$single_quote$single_quote flags='readOnly'"
    EOF
      if grep -Fq "library=${nss_latest}/lib/libsoftokn3.so" "$work/loader.cfg"; then
        echo "[PASS] T23 SunPKCS11 config names nss_latest libsoftokn3.so"
      else
        echo "[FAIL] T23 loader config library missing"
        exit 1
      fi

      cp ${./fixtures/NssProviderProbe.java} "$work/NssProviderProbe.java"
      ${jdk17}/bin/javac -d "$work/classes" "$work/NssProviderProbe.java"

      run_probe() {
        local out_file="$1"
        local password="$2"
        env -i \
          HOME="$work/home" \
          TMPDIR="$work/tmp" \
          PATH="${jdk17}/bin:${coreutils}/bin:${gnugrep}/bin" \
          LANG=C LC_ALL=C \
          timeout 60 ${jdk17}/bin/java \
            -Duser.home="$work/home" \
            -Djava.io.tmpdir="$work/tmp" \
            -Djava.awt.headless=true \
            -cp "$work/classes" NssProviderProbe \
            --config "$work/loader.cfg" \
            --password "$password" \
            --alias probe-signer \
          > "$out_file" 2>&1
      }

      if run_probe "$work/success.out" "$test_pass"; then
        success_rc=0
      else
        success_rc=$?
      fi
      if [ "$success_rc" -eq 0 ] \
          && grep -Fq "PROVIDER_RESULT=OK" "$work/success.out" \
          && grep -Fq "PROVIDER_TEST=provider-interoperability-not-autofirma-signing" "$work/success.out" \
          && grep -Fq "PROVIDER_ALIAS=probe-signer" "$work/success.out" \
          && grep -Fq "PROVIDER_ALGORITHM=SHA256withRSA" "$work/success.out" \
          && grep -Fq "sign/verify=OK" "$work/success.out"; then
        echo "[PASS] T23 explicit SunPKCS11 sign/verify SHA256withRSA with expected alias"
      else
        echo "[FAIL] T23 successful provider sign/verify failed rc=$success_rc"
        sed 's/^/       /' "$work/success.out" || true
        exit 1
      fi
      if grep -Fq "$test_pass" "$work/success.out"; then
        echo "[FAIL] T23 password leaked into provider probe output"
        exit 1
      else
        echo "[PASS] T23 provider probe output does not contain password"
      fi

      wrong_pass="wrong-password-sentinel"
      if run_probe "$work/wrong.out" "$wrong_pass"; then
        wrong_rc=0
      else
        wrong_rc=$?
      fi
      if [ "$wrong_rc" -eq 4 ] \
          && grep -Fq "PROVIDER_STAGE=keystore-load" "$work/wrong.out" \
          && grep -Fq "PROVIDER_ERROR=java.io.IOException:load failed" "$work/wrong.out" \
          && grep -Fq "PROVIDER_RESULT=FAILED" "$work/wrong.out" \
          && ! grep -Fq "sign/verify=OK" "$work/wrong.out" \
          && ! grep -Fq "PROVIDER_RESULT=OK" "$work/wrong.out"; then
        echo "[PASS] T23 fresh JVM wrong password fails specifically at keystore login"
      else
        echo "[FAIL] T23 wrong-password login failure assertion failed rc=$wrong_rc"
        sed 's/^/       /' "$work/wrong.out" || true
        exit 1
      fi
      if grep -Fq "$wrong_pass" "$work/wrong.out" || grep -Fq "$test_pass" "$work/wrong.out"; then
        echo "[FAIL] T23 password leaked into wrong-password probe output"
        exit 1
      else
        echo "[PASS] T23 wrong-password output does not contain password"
      fi

      if [ -f "${nss_latest}/lib/libsoftokn3.so" ]; then
        echo "[PASS] NSS architecture-filter coverage fixture libsoftokn3.so present"
      else
        echo "[FAIL] NSS architecture-filter coverage fixture libsoftokn3.so missing"
        exit 1
      fi

      cp ${./fixtures/NssAutodetectProbe.java} "$work/NssAutodetectProbe.java"
      mkdir -p "$work/autodetect-classes"
      ${jdk17}/bin/javac \
        -cp "${autofirmaJars}/lib/Autofirma/autofirma.jar" \
        -d "$work/autodetect-classes" \
        "$work/NssAutodetectProbe.java"

      # Deterministic ELF64 little-endian header with e_machine=0x00B7
      # (EM_AARCH64) at offsets 18-19. Synthetic test data, not a real library.
      printf '%b' '\x7fELF\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x03\x00\xb7\x00\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x40\x00\x38\x00\x00\x00\x40\x00\x00\x00\x00\x00' > "$work/arm64.elf"

      if env -i \
          HOME="$work/home" \
          TMPDIR="$work/tmp" \
          PATH="${jdk17}/bin:${coreutils}/bin:${gnugrep}/bin" \
          LANG=C LC_ALL=C \
          timeout 60 ${jdk17}/bin/java \
            -Duser.home="$work/home" \
            -Djava.io.tmpdir="$work/tmp" \
            -Djava.awt.headless=true \
            -cp "$work/autodetect-classes:${autofirmaJars}/lib/Autofirma/autofirma.jar" \
            NssAutodetectProbe \
            --real-elf "${nss_latest}/lib/libsoftokn3.so" \
            --arm64-elf "$work/arm64.elf" \
          > "$work/autodetect.out" 2>&1; then
        autodetect_rc=0
      else
        autodetect_rc=$?
      fi
      if [ "$autodetect_rc" -eq 0 ] \
          && grep -Fq "AUTODETECT_JAVA_ARCH=64" "$work/autodetect.out" \
          && grep -Fq "AUTODETECT_JAVA_MACHINE=AMD64" "$work/autodetect.out" \
          && grep -Fq "AUTODETECT_ARM64_MACHINE=ARM64" "$work/autodetect.out" \
          && grep -Fq "AUTODETECT_ARM64_ARCHMATCH=false" "$work/autodetect.out" \
          && grep -Fq "AUTODETECT_REAL_ARCHMATCH=true" "$work/autodetect.out" \
          && grep -Fq "AUTODETECT_RESULT=OK" "$work/autodetect.out" \
          && ! grep -Fq "AUTODETECT_RESULT=FAILED" "$work/autodetect.out"; then
        echo "[PASS] NSS architecture-filter coverage: packaged ElfParser detects ARM64 ELF, archMatches rejects it and matches real x86_64 libsoftokn3"
      else
        echo "[FAIL] NSS architecture-filter coverage failed rc=$autodetect_rc"
        sed 's/^/       /' "$work/autodetect.out" || true
        exit 1
      fi

      mkdir -p $out
      echo "autofirma NSS provider checks passed" > $out/result
  ''
