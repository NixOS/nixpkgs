{
  lib,
  stdenv,
  fetchurl,
  unzip,
  dpkg,
  runCommand,
  writeScript,
  buildFHSEnv,
  symlinkJoin,
  makeDesktopItem,
  jdk17,
  nss,
  nss_latest,
  nspr,
  openssl,
  util-linux,
  callPackage,
}:

let
  version = "1.9";

  # AutoFirma 1.9 is published under the versioned autofirma19 directory.
  # The unversioned archive URL may serve an older release.
  # https://firmaelectronica.gob.es/Home/Descargas.html
  srcZip = fetchurl {
    url = "https://firmaelectronica.gob.es/content/dam/firmaelectronica/descargas-software/autofirma19/Autofirma_Linux_Debian.zip";
    hash = "sha256-wpwlHy7p8A38h/lYJnfb1DaoNWWYarBBf/Blzq5xZ5g=";
  };

  autofirmaJars = stdenv.mkDerivation {
    pname = "autofirma-jars";
    inherit version;
    src = srcZip;

    nativeBuildInputs = [
      unzip
      dpkg
    ];

    unpackPhase = ''
      runHook preUnpack
      unzip $src
      # The 1.9 archive contains a single Debian package (.deb).
      dpkg-deb -x *.deb unpacked
      dpkg-deb -e *.deb unpacked-control
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out/lib/Autofirma $out/share/Autofirma $out/share/doc/autofirma
      cp unpacked/usr/lib/Autofirma/autofirma.jar $out/lib/Autofirma/
      cp unpacked/usr/lib/Autofirma/autofirmaConfigurador.jar $out/lib/Autofirma/
      cp unpacked/usr/lib/Autofirma/Autofirma.png $out/lib/Autofirma/
      cp unpacked/usr/share/Autofirma/Autofirma.svg $out/share/Autofirma/
      (cd $out/lib/Autofirma && sha256sum autofirma.jar autofirmaConfigurador.jar Autofirma.png > payload.sha256)
      install -Dm0644 unpacked/usr/share/doc/Autofirma/copyright $out/share/doc/autofirma/copyright
      install -Dm0644 unpacked-control/copyright $out/share/doc/autofirma/copyright.control
      install -Dm0644 unpacked/usr/share/common-licenses/gpl-2.0.txt $out/share/doc/autofirma/gpl-2.0.txt
      install -Dm0644 unpacked/usr/share/common-licenses/eupl-1.1.txt $out/share/doc/autofirma/eupl-1.1.txt
      runHook postInstall
    '';
  };

  # AutoFirma's Linux NSS search checks for a libsoftokn3.so that matches the
  # JVM architecture. Expose nss_latest and NSPR under /usr/lib64/firefox as a
  # fallback.
  nssFirefoxCompat = runCommand "nss-firefox-compat" { } ''
    mkdir -p $out/lib/firefox
    for f in ${nss_latest}/lib/lib*.so* ${nspr}/lib/lib*.so*; do
      ln -s "$f" $out/lib/firefox/
    done
  '';

  # The configurator writes autofirma.pfx, Autofirma_ROOT.cer and its scripts
  # next to the running JARs, so a store JAR fails with EROFS. The application
  # looks for autofirma.pfx next to its JARs first and then in
  # ~/.afirma/Autofirma. Copy the payload to a user-writable directory.
  #
  # The launchers hold the payload lock shared while using the verified payload
  # and take it exclusively to stage a replacement when verification fails.
  # The payload lock protects only the payload; PFX, certificates and profile
  # stores are separate. APP_DIR and its parents are assumed trusted
  # user-controlled directories.
  setupScript = ''
    APP_DIR="$HOME/.local/share/autofirma"
    MARKER="$APP_DIR/.nix-version"
    PAYLOAD_LOCK="$APP_DIR/.payload.lock"
    SETUP_LOCK="$APP_DIR/.setup.lock"
    STORE_DIR="${autofirmaJars}/lib/Autofirma"
    MANIFEST="$STORE_DIR/payload.sha256"
    MANIFEST_HASH=""
    EXPECTED_MARKER_HASH=""
    LOCK_TIMEOUT=30
    LOCK_MAX_RETRIES=5
    PAYLOAD_FILES=(autofirma.jar autofirmaConfigurador.jar Autofirma.png)
    declare -A BACKUP_PRESENT=()
    declare -A BACKUP_MODE=()
    declare -A ATTEMPTED=()

    # Shared XDG_CONFIG_HOME rule: use it only when nonempty and absolute;
    # unset, empty or relative values fall back to $HOME/.config.
    xdg_config_base() {
      local base="''${XDG_CONFIG_HOME:-}"
      if [ -n "$base" ] && [[ "$base" == /* ]]; then
        printf '%s\n' "$base"
      else
        printf '%s\n' "$HOME/.config"
      fi
    }

    ensure_app_dir() {
      if [ -L "$APP_DIR" ]; then
        echo "[-] Refusing symlinked AutoFirma directory: $APP_DIR" >&2
        return 1
      fi
      if [ -e "$APP_DIR" ] && [ ! -d "$APP_DIR" ]; then
        echo "[-] AutoFirma path is not a directory: $APP_DIR" >&2
        return 1
      fi
      if [ ! -e "$APP_DIR" ]; then
        if ! mkdir -p -- "$HOME/.local/share"; then
          echo "[-] Failed to create AutoFirma directory parent: $HOME/.local/share" >&2
          return 1
        fi
        if ! (umask 077; mkdir -- "$APP_DIR") 2>/dev/null; then
          if [ -L "$APP_DIR" ] || [ ! -d "$APP_DIR" ]; then
            echo "[-] Failed to create AutoFirma directory: $APP_DIR" >&2
            return 1
          fi
        fi
      fi
      if [ -L "$APP_DIR" ] || [ ! -d "$APP_DIR" ] || [ ! -O "$APP_DIR" ]; then
        echo "[-] Invalid AutoFirma directory: $APP_DIR" >&2
        return 1
      fi
      if ! chmod 700 -- "$APP_DIR"; then
        echo "[-] Failed to set permissions on AutoFirma directory: $APP_DIR" >&2
        return 1
      fi
      return 0
    }

    ensure_private_file() {
      local file="$1"
      if [ -L "$file" ]; then
        echo "[-] Refusing symlinked file: $file" >&2
        return 1
      fi
      if [ ! -f "$file" ]; then
        echo "[-] Not a regular file: $file" >&2
        return 1
      fi
      if [ ! -O "$file" ]; then
        echo "[-] File is not owned by the current user: $file" >&2
        return 1
      fi
      if ! chmod 600 "$file"; then
        echo "[-] Failed to set permissions on file: $file" >&2
        return 1
      fi
      return 0
    }

    repair_sensitive_files() {
      local file
      for file in \
          "$APP_DIR/autofirma.pfx" \
          "$APP_DIR/Autofirma_ROOT.cer" \
          "$APP_DIR/autofirma_ROOT.cer" \
          "$APP_DIR/AutoFirma_ROOT.cer"; do
        if [ -e "$file" ] || [ -L "$file" ]; then
          ensure_private_file "$file" || return 1
        fi
      done
      return 0
    }

    sha256_hex_file() {
      local file="$1"
      local out hash
      if [ -L "$file" ] || [ ! -f "$file" ]; then
        echo "[-] Missing or invalid file for hashing: $file" >&2
        return 1
      fi
      if ! out="$(sha256sum -- "$file")"; then
        echo "[-] Failed to hash file: $file" >&2
        return 1
      fi
      hash="''${out%% *}"
      # GNU coreutils prefixes the digest with a backslash when the filename
      # contains newline or backslash characters.
      hash="''${hash#\\}"
      if [[ ! "$hash" =~ ^[0-9a-f]{64}$ ]]; then
        echo "[-] Invalid SHA-256 output for file: $file" >&2
        return 1
      fi
      printf '%s\n' "$hash"
      return 0
    }

    ensure_manifest_ready() {
      if [ -z "$MANIFEST_HASH" ]; then
        if [ -L "$MANIFEST" ] || [ ! -f "$MANIFEST" ]; then
          echo "[-] Missing payload manifest: $MANIFEST" >&2
          return 1
        fi
        if ! MANIFEST_HASH="$(sha256_hex_file "$MANIFEST")"; then
          echo "[-] Failed to hash payload manifest: $MANIFEST" >&2
          return 1
        fi
      fi
      if [ -z "$EXPECTED_MARKER_HASH" ]; then
        local out hash
        if ! out="$(set -o pipefail; printf '%s\n%s\n' "${version}" "$MANIFEST_HASH" | sha256sum)"; then
          echo "[-] Failed to compute expected version marker hash" >&2
          return 1
        fi
        hash="''${out%% *}"
        if [[ ! "$hash" =~ ^[0-9a-f]{64}$ ]]; then
          echo "[-] Invalid expected version marker hash" >&2
          return 1
        fi
        EXPECTED_MARKER_HASH="$hash"
      fi
      return 0
    }

    marker_valid() {
      local actual
      if [ -z "$EXPECTED_MARKER_HASH" ]; then
        return 1
      fi
      if [ -L "$MARKER" ] || [ ! -f "$MARKER" ] || [ ! -O "$MARKER" ]; then
        return 1
      fi
      actual="$(sha256_hex_file "$MARKER" 2>/dev/null)" || return 1
      [ "$actual" = "$EXPECTED_MARKER_HASH" ]
    }

    verify_payload_files() {
      local name file
      for name in "''${PAYLOAD_FILES[@]}"; do
        file="$APP_DIR/$name"
        if [ -L "$file" ] || [ ! -f "$file" ] || [ ! -O "$file" ]; then
          return 1
        fi
      done
      if ! (cd "$APP_DIR" && sha256sum -c -- "$MANIFEST" >/dev/null 2>&1); then
        return 1
      fi
      return 0
    }

    verify_payload_state() {
      if ! marker_valid; then
        return 1
      fi
      if ! verify_payload_files; then
        return 1
      fi
      return 0
    }

    validate_private_lock_file() {
      local path="$1"
      local mode
      if [ -L "$path" ]; then
        echo "[-] Refusing symlinked lock file: $path" >&2
        return 1
      fi
      if [ ! -f "$path" ]; then
        echo "[-] Lock file is not a regular file: $path" >&2
        return 1
      fi
      if [ ! -O "$path" ]; then
        echo "[-] Lock file is not owned by the current user: $path" >&2
        return 1
      fi
      if ! mode="$(stat -Lc '%a' -- "$path" 2>/dev/null)"; then
        echo "[-] Failed to inspect lock file: $path" >&2
        return 1
      fi
      if [ "$mode" != "600" ]; then
        echo "[-] Lock file has unsafe permissions: $path" >&2
        return 1
      fi
      return 0
    }

    prepare_lock_file() {
      local path="$1"
      if [ -e "$path" ] || [ -L "$path" ]; then
        validate_private_lock_file "$path" || return 1
        return 0
      fi
      if ! (umask 077; set -C; : > "$path") 2>/dev/null; then
        if [ -L "$path" ] || [ ! -f "$path" ] || [ ! -O "$path" ]; then
          echo "[-] Failed to create lock file safely: $path" >&2
          return 1
        fi
      fi
      validate_private_lock_file "$path" || return 1
      return 0
    }

    check_lock_fd_identity() {
      local fd="$1"
      local path="$2"
      local path_id fd_id
      if ! path_id="$(stat -Lc '%d:%i' -- "$path" 2>/dev/null)" || [ -z "$path_id" ]; then
        echo "[-] Failed to identify lock file: $path" >&2
        return 1
      fi
      if ! fd_id="$(stat -Lc '%d:%i' "/proc/self/fd/$fd" 2>/dev/null)" || [ -z "$fd_id" ]; then
        echo "[-] Failed to identify open lock descriptor for: $path" >&2
        return 1
      fi
      if [ "$path_id" != "$fd_id" ]; then
        echo "[-] Lock file changed while opening: $path" >&2
        return 1
      fi
      return 0
    }

    open_payload_lock() {
      prepare_lock_file "$PAYLOAD_LOCK" || return 1
      if ! exec 9<>"$PAYLOAD_LOCK"; then
        echo "[-] Failed to open payload lock: $PAYLOAD_LOCK" >&2
        return 1
      fi
      if ! check_lock_fd_identity 9 "$PAYLOAD_LOCK"; then
        exec 9>&-
        return 1
      fi
      return 0
    }

    acquire_setup_lock() {
      prepare_lock_file "$SETUP_LOCK" || return 1
      if ! exec 8<>"$SETUP_LOCK"; then
        echo "[-] Failed to open setup lock: $SETUP_LOCK" >&2
        return 1
      fi
      if ! check_lock_fd_identity 8 "$SETUP_LOCK"; then
        exec 8>&-
        return 1
      fi
      if ! flock -x -w "$LOCK_TIMEOUT" 8; then
        echo "[-] Timed out waiting for AutoFirma setup lock: $SETUP_LOCK" >&2
        exec 8>&-
        return 1
      fi
      return 0
    }

    remaining_lock_seconds() {
      local rem=$((LOCK_DEADLINE - SECONDS))
      if [ "$rem" -lt 0 ]; then
        rem=0
      fi
      printf '%s\n' "$rem"
    }

    payload_lock_timeout_error() {
      local published="$1"
      if [ "$published" -eq 1 ]; then
        echo "[-] AutoFirma payload installed but could not acquire shared lease; not launching" >&2
      else
        echo "[-] Timed out waiting for AutoFirma payload lock: $PAYLOAD_LOCK" >&2
      fi
    }

    validate_state_path() {
      local path="$1"
      local label="$2"
      if [ -L "$path" ]; then
        echo "[-] Refusing symlinked $label: $path" >&2
        return 1
      fi
      if [ -e "$path" ]; then
        if [ ! -f "$path" ] || [ ! -O "$path" ]; then
          echo "[-] Invalid $label: $path" >&2
          return 1
        fi
      fi
      return 0
    }

    remove_current_txn_dir() {
      local dir="$1"
      if [ -z "$dir" ]; then
        return 0
      fi
      if ! rm -rf -- "$dir"; then
        echo "[-] Failed to remove transaction directory: $dir" >&2
        return 1
      fi
      if [ -e "$dir" ] || [ -L "$dir" ]; then
        echo "[-] Transaction directory still exists: $dir" >&2
        return 1
      fi
      return 0
    }

    backup_state_file() {
      local name="$1"
      local src="$2"
      local dst="$BACKUP_DIR/$name"
      local mode
      if [ -e "$src" ] || [ -L "$src" ]; then
        if ! mode="$(stat -c '%a' -- "$src" 2>/dev/null)" || [ -z "$mode" ]; then
          echo "[-] Failed to inspect state file before backup: $src" >&2
          return 1
        fi
        if ! (umask 077; cp -- "$src" "$dst"); then
          echo "[-] Failed to back up state file: $src" >&2
          return 1
        fi
        if [ -L "$dst" ] || [ ! -f "$dst" ] || [ ! -O "$dst" ]; then
          echo "[-] Invalid backup file: $dst" >&2
          return 1
        fi
        if ! chmod 600 -- "$dst"; then
          echo "[-] Failed to protect backup file: $dst" >&2
          return 1
        fi
        if ! cmp -s -- "$src" "$dst"; then
          echo "[-] Backup verification failed for: $src" >&2
          return 1
        fi
        BACKUP_PRESENT["$name"]=1
        BACKUP_MODE["$name"]="$mode"
      else
        BACKUP_PRESENT["$name"]=0
      fi
      return 0
    }

    restore_backup_file() {
      local name="$1"
      local target="$2"
      local restore="$TXN_DIR/restore.$name"
      if [ -L "$restore" ]; then
        echo "[-] Refusing symlinked rollback temporary file: $restore" >&2
        return 1
      fi
      if [ -e "$restore" ]; then
        if ! rm -f -- "$restore"; then
          echo "[-] Failed to remove stale rollback temporary file: $restore" >&2
          return 1
        fi
      fi
      if ! (umask 077; cp -- "$BACKUP_DIR/$name" "$restore"); then
        echo "[-] Failed to stage rollback file: $target" >&2
        return 1
      fi
      if [ -L "$restore" ] || [ ! -f "$restore" ] || [ ! -O "$restore" ]; then
        echo "[-] Invalid rollback temporary file: $restore" >&2
        return 1
      fi
      if ! chmod "''${BACKUP_MODE[$name]:-600}" -- "$restore"; then
        echo "[-] Failed to restore permissions during rollback: $target" >&2
        return 1
      fi
      if ! cmp -s -- "$BACKUP_DIR/$name" "$restore"; then
        echo "[-] Failed to verify rollback temporary file: $target" >&2
        return 1
      fi
      if ! mv -fT -- "$restore" "$target"; then
        echo "[-] Failed to restore file during rollback: $target" >&2
        return 1
      fi
      if [ -L "$target" ] || [ ! -f "$target" ] || [ ! -O "$target" ]; then
        echo "[-] Restored file is invalid: $target" >&2
        return 1
      fi
      if ! cmp -s -- "$BACKUP_DIR/$name" "$target"; then
        echo "[-] Restored file verification failed: $target" >&2
        return 1
      fi
      return 0
    }

    rollback_published_payload() {
      local name target failed=0
      for name in "''${PAYLOAD_FILES[@]}"; do
        if [ "''${ATTEMPTED[$name]:-0}" != "1" ]; then
          continue
        fi
        target="$APP_DIR/$name"
        if [ "''${BACKUP_PRESENT[$name]:-0}" = "1" ]; then
          if ! restore_backup_file "$name" "$target"; then
            echo "[-] Failed to restore previous payload file: $target" >&2
            failed=1
          fi
        else
          if [ -L "$target" ]; then
            echo "[-] Refusing to remove symlinked payload file during rollback: $target" >&2
            failed=1
            continue
          fi
          if [ -e "$target" ]; then
            if [ ! -f "$target" ] || [ ! -O "$target" ]; then
              echo "[-] Refusing to remove invalid payload file during rollback: $target" >&2
              failed=1
              continue
            fi
            if ! rm -f -- "$target"; then
              echo "[-] Failed to remove new payload file during rollback: $target" >&2
              failed=1
              continue
            fi
          fi
          if [ -e "$target" ] || [ -L "$target" ]; then
            echo "[-] New payload file still exists after rollback: $target" >&2
            failed=1
          fi
        fi
      done
      for name in "''${PAYLOAD_FILES[@]}"; do
        target="$APP_DIR/$name"
        if [ "''${BACKUP_PRESENT[$name]:-0}" = "1" ]; then
          if [ -L "$target" ] || [ ! -f "$target" ] || [ ! -O "$target" ]; then
            echo "[-] Rollback verification failed for: $target" >&2
            failed=1
            continue
          fi
          if ! cmp -s -- "$BACKUP_DIR/$name" "$target"; then
            echo "[-] Rollback content verification failed for: $target" >&2
            failed=1
          fi
        else
          if [ -e "$target" ] || [ -L "$target" ]; then
            echo "[-] Rollback verification found unexpected file: $target" >&2
            failed=1
          fi
        fi
      done
      return "$failed"
    }

    rollback_version_marker() {
      local failed=0
      if [ "$MARKER_PUBLISHED" = "1" ]; then
        if [ "''${BACKUP_PRESENT[.nix-version]:-0}" = "1" ]; then
          if ! restore_backup_file ".nix-version" "$MARKER"; then
            echo "[-] Failed to restore previous version marker: $MARKER" >&2
            failed=1
          fi
        else
          if [ -L "$MARKER" ]; then
            echo "[-] Refusing to remove symlinked version marker during rollback: $MARKER" >&2
            failed=1
          elif [ -e "$MARKER" ]; then
            if [ ! -f "$MARKER" ] || [ ! -O "$MARKER" ]; then
              echo "[-] Refusing to remove invalid version marker during rollback: $MARKER" >&2
              failed=1
            elif ! rm -f -- "$MARKER"; then
              echo "[-] Failed to remove new version marker during rollback: $MARKER" >&2
              failed=1
            fi
          fi
          if [ -e "$MARKER" ] || [ -L "$MARKER" ]; then
            echo "[-] Version marker still exists after rollback: $MARKER" >&2
            failed=1
          fi
        fi
      fi
      if [ "''${BACKUP_PRESENT[.nix-version]:-0}" = "1" ]; then
        if [ -L "$MARKER" ] || [ ! -f "$MARKER" ] || [ ! -O "$MARKER" ]; then
          echo "[-] Version marker rollback verification failed: $MARKER" >&2
          failed=1
        elif ! cmp -s -- "$BACKUP_DIR/.nix-version" "$MARKER"; then
          echo "[-] Version marker content verification failed: $MARKER" >&2
          failed=1
        fi
      else
        if [ -e "$MARKER" ] || [ -L "$MARKER" ]; then
          echo "[-] Version marker exists after rollback: $MARKER" >&2
          failed=1
        fi
      fi
      return "$failed"
    }

    rollback_after_failure() {
      local payload_ok=1 marker_ok=1
      if ! rollback_published_payload; then
        payload_ok=0
      fi
      if [ "$payload_ok" -eq 1 ]; then
        if ! rollback_version_marker; then
          marker_ok=0
        fi
      else
        marker_ok=0
        echo "[-] Skipped version marker rollback because payload rollback failed" >&2
      fi
      if [ "$payload_ok" -eq 1 ] && [ "$marker_ok" -eq 1 ]; then
        echo "[-] AutoFirma payload update failed; previous state restored" >&2
        if ! remove_current_txn_dir "$TXN_DIR"; then
          echo "[-] Failed to clean transaction artifacts after rollback: $TXN_DIR" >&2
        fi
      else
        echo "[-] AutoFirma payload rollback failed; retaining backup at: $BACKUP_DIR" >&2
      fi
      return 1
    }

    install_payload_transaction() {
      local name target marker_tmp actual_hash
      TXN_DIR=""
      BACKUP_DIR=""
      STAGE_DIR=""
      MARKER_PUBLISHED=0
      BACKUP_PRESENT=()
      BACKUP_MODE=()
      ATTEMPTED=()
      for name in "''${PAYLOAD_FILES[@]}"; do
        validate_state_path "$APP_DIR/$name" "AutoFirma payload file" || return 1
      done
      validate_state_path "$MARKER" "version marker" || return 1

      if ! TXN_DIR="$(umask 077; mktemp -d "$APP_DIR/.autofirma-txn.XXXXXX")"; then
        echo "[-] Failed to create payload transaction directory" >&2
        return 1
      fi
      if [ -z "$TXN_DIR" ] || [ -L "$TXN_DIR" ] || [ ! -d "$TXN_DIR" ] || [ ! -O "$TXN_DIR" ]; then
        echo "[-] Invalid payload transaction directory: $TXN_DIR" >&2
        return 1
      fi
      if ! chmod 700 -- "$TXN_DIR"; then
        echo "[-] Failed to set permissions on payload transaction directory: $TXN_DIR" >&2
        remove_current_txn_dir "$TXN_DIR" || true
        return 1
      fi
      BACKUP_DIR="$TXN_DIR/backup"
      STAGE_DIR="$TXN_DIR/stage"
      if ! (umask 077; mkdir -- "$BACKUP_DIR" "$STAGE_DIR"); then
        echo "[-] Failed to create payload transaction directories" >&2
        remove_current_txn_dir "$TXN_DIR" || true
        return 1
      fi
      for target in "$BACKUP_DIR" "$STAGE_DIR"; do
        if [ -L "$target" ] || [ ! -d "$target" ] || [ ! -O "$target" ]; then
          echo "[-] Invalid payload transaction directory: $target" >&2
          remove_current_txn_dir "$TXN_DIR" || true
          return 1
        fi
        if ! chmod 700 -- "$target"; then
          echo "[-] Failed to set permissions on payload transaction directory: $target" >&2
          remove_current_txn_dir "$TXN_DIR" || true
          return 1
        fi
      done

      for name in "''${PAYLOAD_FILES[@]}"; do
        if ! backup_state_file "$name" "$APP_DIR/$name"; then
          remove_current_txn_dir "$TXN_DIR" || true
          return 1
        fi
      done
      if ! backup_state_file ".nix-version" "$MARKER"; then
        remove_current_txn_dir "$TXN_DIR" || true
        return 1
      fi

      for name in "''${PAYLOAD_FILES[@]}"; do
        if ! (umask 077; cp -- "$STORE_DIR/$name" "$STAGE_DIR/$name"); then
          echo "[-] Failed to stage payload file: $name" >&2
          remove_current_txn_dir "$TXN_DIR" || true
          return 1
        fi
        if [ -L "$STAGE_DIR/$name" ] || [ ! -f "$STAGE_DIR/$name" ] || [ ! -O "$STAGE_DIR/$name" ]; then
          echo "[-] Invalid staged payload file: $STAGE_DIR/$name" >&2
          remove_current_txn_dir "$TXN_DIR" || true
          return 1
        fi
        if ! chmod 600 -- "$STAGE_DIR/$name"; then
          echo "[-] Failed to set permissions on staged payload file: $STAGE_DIR/$name" >&2
          remove_current_txn_dir "$TXN_DIR" || true
          return 1
        fi
      done
      if ! (cd "$STAGE_DIR" && sha256sum -c -- "$MANIFEST" >/dev/null 2>&1); then
        echo "[-] Staged payload failed manifest verification" >&2
        remove_current_txn_dir "$TXN_DIR" || true
        return 1
      fi

      for name in "''${PAYLOAD_FILES[@]}"; do
        ATTEMPTED["$name"]=1
        if ! mv -fT -- "$STAGE_DIR/$name" "$APP_DIR/$name"; then
          echo "[-] Failed to replace AutoFirma payload file: $APP_DIR/$name" >&2
          rollback_after_failure
          return 1
        fi
      done
      if ! verify_payload_files; then
        echo "[-] Verification failed after publishing AutoFirma payload" >&2
        rollback_after_failure
        return 1
      fi

      marker_tmp="$TXN_DIR/.nix-version.tmp"
      if ! (umask 077; printf '%s\n%s\n' "${version}" "$MANIFEST_HASH" > "$marker_tmp"); then
        echo "[-] Failed to write temporary version marker" >&2
        rollback_after_failure
        return 1
      fi
      if [ -L "$marker_tmp" ] || [ ! -f "$marker_tmp" ] || [ ! -O "$marker_tmp" ]; then
        echo "[-] Invalid temporary version marker: $marker_tmp" >&2
        rollback_after_failure
        return 1
      fi
      if ! chmod 600 -- "$marker_tmp"; then
        echo "[-] Failed to set permissions on temporary version marker: $marker_tmp" >&2
        rollback_after_failure
        return 1
      fi
      if ! actual_hash="$(sha256_hex_file "$marker_tmp")" || [ "$actual_hash" != "$EXPECTED_MARKER_HASH" ]; then
        echo "[-] Temporary version marker verification failed" >&2
        rollback_after_failure
        return 1
      fi
      MARKER_PUBLISHED=1
      if ! mv -fT -- "$marker_tmp" "$MARKER"; then
        echo "[-] Failed to publish version marker: $MARKER" >&2
        rollback_after_failure
        return 1
      fi
      if ! verify_payload_state; then
        echo "[-] Verification failed after publishing version marker" >&2
        rollback_after_failure
        return 1
      fi
      if ! remove_current_txn_dir "$TXN_DIR"; then
        echo "[-] AutoFirma payload installed but transaction cleanup failed" >&2
        return 1
      fi
      TXN_DIR=""
      BACKUP_DIR=""
      STAGE_DIR=""
      return 0
    }

    acquire_payload_ready() {
      local attempt=0 rem published=0
      if ! ensure_manifest_ready; then
        return 1
      fi
      if ! open_payload_lock; then
        return 1
      fi
      LOCK_DEADLINE=$((SECONDS + LOCK_TIMEOUT))
      while [ "$attempt" -lt "$LOCK_MAX_RETRIES" ]; do
        attempt=$((attempt + 1))
        rem="$(remaining_lock_seconds)"
        if [ "$rem" -le 0 ]; then
          payload_lock_timeout_error "$published"
          flock -u 9 2>/dev/null || true
          return 1
        fi
        if ! flock -s -w "$rem" 9; then
          payload_lock_timeout_error "$published"
          return 1
        fi
        if verify_payload_state; then
          return 0
        fi
        if ! flock -u 9; then
          echo "[-] Failed to release shared payload lock" >&2
          return 1
        fi
        rem="$(remaining_lock_seconds)"
        if [ "$rem" -le 0 ]; then
          payload_lock_timeout_error "$published"
          return 1
        fi
        if ! flock -x -w "$rem" 9; then
          payload_lock_timeout_error "$published"
          return 1
        fi
        if verify_payload_state; then
          if ! flock -u 9; then
            echo "[-] Failed to release exclusive payload lock" >&2
            return 1
          fi
          continue
        fi
        if ! install_payload_transaction; then
          flock -u 9 2>/dev/null || true
          return 1
        fi
        published=1
        if ! flock -u 9; then
          echo "[-] Failed to release exclusive payload lock after update" >&2
          return 1
        fi
      done
      if [ "$published" -eq 1 ]; then
        echo "[-] AutoFirma payload installed but could not acquire shared lease; not launching" >&2
      else
        echo "[-] Could not verify AutoFirma payload state; not launching" >&2
      fi
      return 1
    }

    # Resolve the Java launcher by scanning PATH in order so launch failures
    # can be reported with a wrapper diagnostic and a stable exit code: 127
    # when no runtime is present and 126 when PATH entries exist but none is
    # executable.
    resolve_java() {
      local dir candidate saw_nonexec=0
      local -a path_dirs=()
      JAVA_BIN=""
      IFS=':' read -r -a path_dirs <<< "''${PATH:-}"
      for dir in "''${path_dirs[@]}"; do
        if [ -z "$dir" ]; then
          dir="."
        fi
        candidate="$dir/java"
        if [ -e "$candidate" ] || [ -L "$candidate" ]; then
          if [ -f "$candidate" ] && [ -x "$candidate" ]; then
            JAVA_BIN="$candidate"
            return 0
          fi
          saw_nonexec=1
        fi
      done
      if [ "$saw_nonexec" -eq 1 ]; then
        echo "[-] Java runtime is not executable: java" >&2
        return 126
      fi
      echo "[-] Java runtime not found: java" >&2
      return 127
    }
  '';

  fhsTargetPkgs = _: [
    jdk17
    nss_latest
    nss_latest.tools
    nspr
    openssl
    nssFirefoxCompat
    util-linux
  ];

  autofirmaRun = writeScript "autofirma-run" ''
    #!/bin/bash
    ${setupScript}
    on_app_signal() {
      local code="$1"
      echo "[-] AutoFirma launch canceled" >&2
      exit "$code"
    }
    trap 'on_app_signal 130' INT
    trap 'on_app_signal 143' TERM
    if ! ensure_app_dir; then
      exit 1
    fi
    if ! repair_sensitive_files; then
      exit 1
    fi
    if ! acquire_payload_ready; then
      exit 1
    fi

    # The supported profile override is a defined AFIRMA_NSS_PROFILES_INI
    # variable; a defined empty value opts out of automatic XDG discovery.
    # Property-only JVM overrides are not part of the supported contract. If the
    # selected profiles.ini points outside the profile roots scanned by
    # autofirma-setup, its certificates are not managed by the setup command.
    JAVA_OPTS=(
      -Djdk.tls.maxHandshakeMessageSize=65536
      -Dswing.defaultlaf=javax.swing.plaf.metal.MetalLookAndFeel
    )
    if [ "''${AFIRMA_NSS_PROFILES_INI+x}" = "x" ]; then
      if [ -n "$AFIRMA_NSS_PROFILES_INI" ]; then
        JAVA_OPTS+=(-Des.gob.afirma.keystores.mozilla.UseEnvironmentVariables=true)
      fi
    else
      xdg_base="$(xdg_config_base)"
      xdg_profiles="$xdg_base/mozilla/firefox/profiles.ini"
      if [ ! -L "$xdg_profiles" ] && [ -f "$xdg_profiles" ] && [ -r "$xdg_profiles" ]; then
        export AFIRMA_NSS_PROFILES_INI="$xdg_profiles"
        JAVA_OPTS+=(-Des.gob.afirma.keystores.mozilla.UseEnvironmentVariables=true)
      fi
    fi
    if ! cd "$APP_DIR"; then
      echo "[-] Failed to enter AutoFirma directory: $APP_DIR" >&2
      exit 1
    fi
    resolve_java || exit $?
    # Upstream mixes hardcoded light surfaces with the GTK look and feel, so
    # force the light Adwaita theme instead of inheriting a dark desktop theme.
    export GTK_THEME=Adwaita
    exec "$JAVA_BIN" "''${JAVA_OPTS[@]}" -jar "$APP_DIR/autofirma.jar" "$@"
  '';

  autofirmaSetupRun = writeScript "autofirma-setup-run" ''
    #!/bin/bash
    ${setupScript}
    CONFIGURATOR_PID=""
    SETUP_CANCELED=0
    on_setup_signal() {
      local code="$1"
      if [ "$SETUP_CANCELED" -eq 1 ]; then
        exit "$code"
      fi
      SETUP_CANCELED=1
      echo "[-] AutoFirma setup canceled" >&2
      # Cooperative cancellation: signal only the configurator child and
      # wait for it to exit; no SIGKILL escalation is performed here.
      if [ -n "$CONFIGURATOR_PID" ]; then
        kill -TERM "$CONFIGURATOR_PID" 2>/dev/null || true
        wait "$CONFIGURATOR_PID" 2>/dev/null || true
        CONFIGURATOR_PID=""
      fi
      exit "$code"
    }
    trap 'on_setup_signal 130' INT
    trap 'on_setup_signal 143' TERM
    if ! ensure_app_dir; then
      exit 1
    fi
    if ! acquire_setup_lock; then
      exit 1
    fi
    if ! repair_sensitive_files; then
      exit 1
    fi
    if ! acquire_payload_ready; then
      exit 1
    fi
    resolve_java || exit $?
    # Scope the forced light GTK theme to the configurator subprocess so the
    # later certificate commands keep the caller's environment unchanged.
    (umask 077; export GTK_THEME=Adwaita; exec "$JAVA_BIN" -jar "$APP_DIR/autofirmaConfigurador.jar" "$@") &
    CONFIGURATOR_PID=$!
    wait "$CONFIGURATOR_PID"
    CONFIGURATOR_RC=$?
    CONFIGURATOR_PID=""

    # The configurator inherits both lock descriptors; release the payload
    # lease afterwards and keep the exclusive setup lock for certificate
    # installation. Process exit closes descriptor 8.
    exec 9>&-

    if [ "$CONFIGURATOR_RC" -ne 0 ]; then
      echo "[-] AutoFirma configurator failed with exit code $CONFIGURATOR_RC" >&2
      exit "$CONFIGURATOR_RC"
    fi

    if ! ensure_app_dir; then
      exit 1
    fi
    if ! repair_sensitive_files; then
      exit 1
    fi

    # The configurator writes script.sh and uninstall.sh on Linux without
    # executing them. Setup imports the root certificate with certutil into
    # supported SQL NSS stores under the configured XDG root and
    # ~/.mozilla/firefox, and into ~/.pki/nssdb. DBM-only stores are skipped.
    #
    # AutoFirma 1.9 writes Autofirma_ROOT.cer. Candidate order is
    # Autofirma_ROOT.cer, autofirma_ROOT.cer, AutoFirma_ROOT.cer; the first entry
    # present (including a dangling symlink) is selected and invalid candidates fail
    # instead of falling back.
    CERT_NAME="SocketAutoFirma"
    CERT_FILE=""
    for candidate in \
        "$APP_DIR/Autofirma_ROOT.cer" \
        "$APP_DIR/autofirma_ROOT.cer" \
        "$APP_DIR/AutoFirma_ROOT.cer"; do
      if [ -e "$candidate" ] || [ -L "$candidate" ]; then
        CERT_FILE="$candidate"
        break
      fi
    done

    if [ -z "$CERT_FILE" ]; then
      echo "[-] Missing AutoFirma root certificate in: $APP_DIR" >&2
      exit 1
    fi

    if [ -n "$CERT_FILE" ]; then
      OLD_CERTUTIL="${nss.tools}/bin/certutil"
      NEW_CERTUTIL="${nss_latest.tools}/bin/certutil"
      OPENSSL="${openssl}/bin/openssl"
      CA_TMP_DIR=""
      STORE_TMP_DIR=""
      CERT_SNAPSHOT=""
      CERT_FP=""
      INSPECT_TARGET_EXACT=0
      INSPECT_CONFLICT=""
      INSPECT_CONFLICT_DIFFERENT_DER=0
      INSPECT_TRUST_MISMATCH=0
      SQL_TARGET_COUNT=0

      cleanup_temp_dir() {
        local dir="$1"
        if [ -z "$dir" ]; then
          return 0
        fi
        if ! rm -rf -- "$dir"; then
          echo "[-] Failed to remove temporary directory: $dir" >&2
          return 1
        fi
        if [ -e "$dir" ] || [ -L "$dir" ]; then
          echo "[-] Temporary directory still exists: $dir" >&2
          return 1
        fi
        return 0
      }

      release_store_tmp() {
        if [ -z "$STORE_TMP_DIR" ]; then
          return 0
        fi
        local dir="$STORE_TMP_DIR"
        STORE_TMP_DIR=""
        cleanup_temp_dir "$dir"
      }

      # Reachable through the EXIT trap.
      # shellcheck disable=SC2329
      cleanup_all_temps() {
        local failed=0
        if ! release_store_tmp; then
          failed=1
        fi
        if [ -n "$CA_TMP_DIR" ]; then
          local dir="$CA_TMP_DIR"
          CA_TMP_DIR=""
          if ! cleanup_temp_dir "$dir"; then
            failed=1
          fi
        fi
        return "$failed"
      }

      # Registered as the EXIT trap handler.
      # shellcheck disable=SC2329
      on_exit_cleanup() {
        local rc=$?
        trap - EXIT INT TERM
        if ! cleanup_all_temps; then
          if [ "$rc" -eq 0 ]; then
            rc=1
          fi
        fi
        exit "$rc"
      }

      trap on_exit_cleanup EXIT
      trap 'on_setup_signal 130' INT
      trap 'on_setup_signal 143' TERM

      create_private_dir() {
        local dir
        dir="$(mktemp -d)" || {
          echo "[-] Failed to create temporary directory" >&2
          return 1
        }
        if [ -z "$dir" ] || [ -L "$dir" ] || [ ! -d "$dir" ] || [ ! -O "$dir" ]; then
          echo "[-] Invalid temporary directory: $dir" >&2
          if [ -n "$dir" ]; then
            rm -rf -- "$dir" >/dev/null 2>&1 || true
          fi
          return 1
        fi
        if ! chmod 700 "$dir"; then
          echo "[-] Failed to set permissions on temporary directory: $dir" >&2
          rm -rf -- "$dir" >/dev/null 2>&1 || true
          return 1
        fi
        printf '%s\n' "$dir"
        return 0
      }

      create_private_pass_file() {
        local dir="$1"
        local file
        file="$(mktemp "$dir/pass.XXXXXX")" || {
          echo "[-] Failed to create password file" >&2
          return 1
        }
        if [ -z "$file" ] || [ -L "$file" ] || [ ! -f "$file" ] || [ ! -O "$file" ]; then
          echo "[-] Invalid password file: $file" >&2
          if [ -n "$file" ]; then
            rm -f -- "$file" >/dev/null 2>&1 || true
          fi
          return 1
        fi
        if ! chmod 600 "$file"; then
          echo "[-] Failed to set permissions on password file: $file" >&2
          rm -f -- "$file" >/dev/null 2>&1 || true
          return 1
        fi
        printf '%s\n' "$file"
        return 0
      }

      sha256_file() {
        local file="$1"
        local hash_out hash
        if [ ! -f "$file" ] || [ ! -s "$file" ]; then
          echo "[-] Empty or missing file for hashing: $file" >&2
          return 1
        fi
        if ! hash_out="$(sha256sum -- "$file")"; then
          echo "[-] Failed to hash file: $file" >&2
          return 1
        fi
        hash="''${hash_out%% *}"
        # GNU coreutils prefixes the digest with a backslash when the filename
        # contains newline or backslash characters.
        hash="''${hash#\\}"
        if [[ ! "$hash" =~ ^[0-9a-f]{64}$ ]]; then
          echo "[-] Invalid SHA-256 output for file: $file" >&2
          return 1
        fi
        printf '%s\n' "$hash"
        return 0
      }

      # Initial read/authentication uses nss_latest, which can read databases
      # created by both nss versions. These probes never mutate the database.
      probe_auth() {
        local certutil_bin="$1"
        local db_dir="$2"
        local pass_file="$3"
        local probe_out probe_rc
        probe_out="$("$certutil_bin" -K -d sql:"$db_dir" -f "$pass_file" </dev/null 2>&1)"
        probe_rc=$?
        case "$probe_out" in
          *SEC_ERROR_BAD_PASSWORD*|*"Incorrect password/PIN entered"*|*SEC_ERROR_TOKEN_NOT_LOGGED_IN*|*"password file contains no data"*|*"No password file"*)
            return 2
            ;;
        esac
        case "$probe_out" in
          *"no keys found"*)
            return 0
            ;;
        esac
        if [ "$probe_rc" -eq 0 ]; then
          return 0
        fi
        return 3
      }

      verify_certutil() {
        local certutil_bin="$1"
        local db_dir="$2"
        local pass_file="$3"
        if ! "$certutil_bin" -L -d sql:"$db_dir" -f "$pass_file" </dev/null >/dev/null 2>&1; then
          return 1
        fi
        probe_auth "$certutil_bin" "$db_dir" "$pass_file"
      }

      # Prefer nss (ESR) when it can read and authenticate: nss_latest may
      # write trust objects or password metadata that older NSS clients cannot
      # use. Fall back to nss_latest for databases that nss cannot open. nss
      # is used only through this absolute path; its libraries stay out of
      # fhsTargetPkgs.
      select_certutil() {
        local db_dir="$1"
        local pass_file="$2"
        if verify_certutil "$OLD_CERTUTIL" "$db_dir" "$pass_file"; then
          printf '%s\n' "$OLD_CERTUTIL"
        else
          printf '%s\n' "$NEW_CERTUTIL"
        fi
        return 0
      }

      inspect_store() {
        local writer="$1"
        local db_dir="$2"
        local pass_file="$3"
        local work_dir="$4"
        local list_out line trust nick export_file hash_out hash idx

        INSPECT_TARGET_EXACT=0
        INSPECT_CONFLICT=""
        INSPECT_CONFLICT_DIFFERENT_DER=0
        INSPECT_TRUST_MISMATCH=0

        if ! list_out="$("$writer" -L -d sql:"$db_dir" -f "$pass_file" </dev/null 2>/dev/null)"; then
          echo "[-] Failed to list certificates in: $db_dir" >&2
          return 1
        fi

        idx=0
        while IFS= read -r line; do
          while [ "''${line% }" != "$line" ]; do
            line="''${line% }"
          done
          [ -n "$line" ] || continue
          case "$line" in
            "Certificate Nickname"*"Trust Attributes"*) continue ;;
            *"SSL,S/MIME,JAR/XPI"*) continue ;;
          esac
          case "$line" in
            *" "*) ;;
            *)
              echo "[-] Unparseable certificate listing in: $db_dir" >&2
              return 1
              ;;
          esac

          trust="''${line##* }"
          nick="''${line% *}"
          while [ "''${nick% }" != "$nick" ]; do
            nick="''${nick% }"
          done
          if [ -z "$nick" ] || [ -z "$trust" ]; then
            echo "[-] Invalid certificate entry in: $db_dir" >&2
            return 1
          fi

          idx=$((idx + 1))
          export_file="$work_dir/cert-$idx.der"
          if ! "$writer" -L -d sql:"$db_dir" -f "$pass_file" -n "$nick" -r </dev/null > "$export_file" 2>/dev/null; then
            echo "[-] Failed to export certificate from: $db_dir" >&2
            return 1
          fi
          if [ ! -s "$export_file" ]; then
            echo "[-] Empty certificate export from: $db_dir" >&2
            return 1
          fi
          if ! hash_out="$(sha256sum -- "$export_file")"; then
            echo "[-] Failed to hash certificate from: $db_dir" >&2
            return 1
          fi
          hash="''${hash_out%% *}"
          if [[ ! "$hash" =~ ^[0-9a-f]{64}$ ]]; then
            echo "[-] Invalid certificate hash from: $db_dir" >&2
            return 1
          fi

          if [ "$nick" = "$CERT_NAME" ]; then
            if [ "$hash" = "$CERT_FP" ]; then
              if [ "$trust" = "C,," ]; then
                INSPECT_TARGET_EXACT=1
              else
                INSPECT_TRUST_MISMATCH=1
              fi
            elif [ -z "$INSPECT_CONFLICT" ]; then
              INSPECT_CONFLICT="SocketAutoFirma nickname holds a different certificate in: $db_dir"
              INSPECT_CONFLICT_DIFFERENT_DER=1
            fi
          elif [ "$hash" = "$CERT_FP" ]; then
            if [ -z "$INSPECT_CONFLICT" ]; then
              INSPECT_CONFLICT="Certificate already present under another nickname in: $db_dir"
            fi
          fi
        done <<< "$list_out"
        return 0
      }

      cleanup_new_entry() {
        local writer="$1"
        local db_dir="$2"
        local pass_file="$3"
        local work_dir="$4"
        local export_file="$work_dir/cleanup.der"
        local hash_out hash

        if ! "$writer" -L -d sql:"$db_dir" -f "$pass_file" -n "$CERT_NAME" -r </dev/null > "$export_file" 2>/dev/null; then
          echo "[-] Could not confirm the newly installed certificate for cleanup in: $db_dir" >&2
          return 1
        fi
        if [ ! -s "$export_file" ]; then
          echo "[-] Could not confirm the newly installed certificate for cleanup in: $db_dir" >&2
          return 1
        fi
        if ! hash_out="$(sha256sum -- "$export_file")"; then
          echo "[-] Could not hash the newly installed certificate in: $db_dir" >&2
          return 1
        fi
        hash="''${hash_out%% *}"
        if [[ ! "$hash" =~ ^[0-9a-f]{64}$ ]] || [ "$hash" != "$CERT_FP" ]; then
          echo "[-] Refusing to remove certificate with unexpected DER from: $db_dir" >&2
          return 1
        fi
        if ! "$writer" -D -d sql:"$db_dir" -n "$CERT_NAME" -f "$pass_file" </dev/null >/dev/null 2>&1; then
          echo "[-] Failed to remove the newly installed certificate from: $db_dir" >&2
          return 1
        fi
        return 0
      }

      fail_store() {
        local message="$1"
        echo "[-] $message" >&2
        release_store_tmp || true
        return 1
      }

      fail_conflict() {
        local db_dir="$1"
        local removal_command
        if [ "$INSPECT_CONFLICT_DIFFERENT_DER" -ne 1 ]; then
          fail_store "$INSPECT_CONFLICT"
          return 1
        fi
        # Printed as escaped data only; never executed.
        printf -v removal_command '%q -D -d %q -n %q' \
          "$NEW_CERTUTIL" "sql:$db_dir" "$CERT_NAME"
        echo "[-] $INSPECT_CONFLICT" >&2
        echo "[i] If you regenerated the AutoFirma CA, verify the existing certificate before removing it." >&2
        echo "[i] Close applications using this database, then remove the obsolete entry with:" >&2
        printf '%s\n' "[i] $removal_command" >&2
        echo "[i] Run autofirma-setup again." >&2
        release_store_tmp || true
        return 1
      }

      install_cert() {
        local db_dir="$1"
        local pass_file="/dev/null"
        local auth_rc read_rc user_pass store_dir writer

        if [ -L "$db_dir/cert9.db" ] || [ ! -f "$db_dir/cert9.db" ] || [ ! -O "$db_dir/cert9.db" ]; then
          fail_store "No regular cert9.db in: $db_dir"
          return 1
        fi
        if [ -L "$db_dir/key4.db" ]; then
          fail_store "Refusing symlinked key4.db in: $db_dir"
          return 1
        fi
        if [ -e "$db_dir/key4.db" ] && { [ ! -f "$db_dir/key4.db" ] || [ ! -O "$db_dir/key4.db" ]; }; then
          fail_store "Invalid key4.db in: $db_dir"
          return 1
        fi
        if [ -L "$db_dir/cert8.db" ]; then
          fail_store "Refusing symlinked cert8.db in: $db_dir"
          return 1
        fi
        if [ -e "$db_dir/cert8.db" ] && { [ ! -f "$db_dir/cert8.db" ] || [ ! -O "$db_dir/cert8.db" ]; }; then
          fail_store "Invalid cert8.db in: $db_dir"
          return 1
        fi
        if ! "$NEW_CERTUTIL" -L -d sql:"$db_dir" -f /dev/null </dev/null >/dev/null 2>&1; then
          fail_store "Cannot read NSS database: $db_dir"
          return 1
        fi
        if [ ! -w "$db_dir" ] || [ ! -w "$db_dir/cert9.db" ] || { [ -e "$db_dir/key4.db" ] && [ ! -w "$db_dir/key4.db" ]; }; then
          fail_store "NSS database is not writable: $db_dir"
          return 1
        fi

        probe_auth "$NEW_CERTUTIL" "$db_dir" /dev/null
        auth_rc=$?
        # Prompt at most once per store, and only on a TTY. If password entry or
        # authentication fails, return before importing the certificate.
        if [ "$auth_rc" -eq 2 ]; then
          if [ ! -t 0 ]; then
            fail_store "NSS database requires a password and stdin is not a terminal: $db_dir"
            return 1
          fi
          IFS= read -r -s -p "[i] NSS database password for $db_dir: " user_pass
          read_rc=$?
          printf '\n' >&2
          if [ "$read_rc" -ne 0 ] || [ -z "$user_pass" ]; then
            user_pass=""
            fail_store "NSS password entry canceled or empty for: $db_dir"
            return 1
          fi
          if ! store_dir="$(create_private_dir)"; then
            user_pass=""
            fail_store "Failed to prepare temporary directory for: $db_dir"
            return 1
          fi
          STORE_TMP_DIR="$store_dir"
          if ! pass_file="$(create_private_pass_file "$store_dir")"; then
            user_pass=""
            fail_store "Failed to prepare password file for: $db_dir"
            return 1
          fi
          if ! printf '%s\n' "$user_pass" > "$pass_file"; then
            user_pass=""
            fail_store "Failed to write password file for: $db_dir"
            return 1
          fi
          user_pass=""
          if [ ! -s "$pass_file" ]; then
            fail_store "Password file was not written for: $db_dir"
            return 1
          fi
          probe_auth "$NEW_CERTUTIL" "$db_dir" "$pass_file"
          auth_rc=$?
          if [ "$auth_rc" -eq 2 ]; then
            fail_store "Incorrect NSS password for: $db_dir"
            return 1
          fi
          if [ "$auth_rc" -ne 0 ]; then
            fail_store "Cannot authenticate to NSS database: $db_dir"
            return 1
          fi
        elif [ "$auth_rc" -ne 0 ]; then
          fail_store "Cannot authenticate to NSS database: $db_dir"
          return 1
        fi

        if [ -z "$STORE_TMP_DIR" ]; then
          if ! store_dir="$(create_private_dir)"; then
            fail_store "Failed to prepare temporary directory for: $db_dir"
            return 1
          fi
          STORE_TMP_DIR="$store_dir"
        fi

        if ! writer="$(select_certutil "$db_dir" "$pass_file")" || [ -z "$writer" ]; then
          fail_store "Failed to select certutil for: $db_dir"
          return 1
        fi
        if ! verify_certutil "$writer" "$db_dir" "$pass_file"; then
          fail_store "Cannot read or authenticate to NSS database with $writer: $db_dir"
          return 1
        fi

        if ! inspect_store "$writer" "$db_dir" "$pass_file" "$STORE_TMP_DIR"; then
          fail_store "Cannot inspect NSS database: $db_dir"
          return 1
        fi
        if [ -n "$INSPECT_CONFLICT" ]; then
          fail_conflict "$db_dir"
          return 1
        fi
        if [ "$INSPECT_TRUST_MISMATCH" -eq 1 ]; then
          if [ "$writer" = "$OLD_CERTUTIL" ]; then
            if ! inspect_store "$NEW_CERTUTIL" "$db_dir" "$pass_file" "$STORE_TMP_DIR"; then
              fail_store "Cannot inspect NSS database: $db_dir"
              return 1
            fi
            if [ -n "$INSPECT_CONFLICT" ]; then
              fail_conflict "$db_dir"
              return 1
            fi
          fi
          if [ "$INSPECT_TARGET_EXACT" -ne 1 ] || [ "$INSPECT_TRUST_MISMATCH" -ne 0 ]; then
            fail_store "SocketAutoFirma has different trust attributes in: $db_dir"
            return 1
          fi
        fi
        if [ "$INSPECT_TARGET_EXACT" -eq 1 ]; then
          if ! release_store_tmp; then
            return 1
          fi
          echo "[+] already trusted in: $db_dir"
          return 0
        fi

        if ! "$writer" -A -d sql:"$db_dir" -n "$CERT_NAME" -i "$CERT_SNAPSHOT" -t "C,," -f "$pass_file" </dev/null >/dev/null 2>&1; then
          cleanup_new_entry "$writer" "$db_dir" "$pass_file" "$STORE_TMP_DIR" || true
          fail_store "Could not install certificate in: $db_dir"
          return 1
        fi
        if ! inspect_store "$writer" "$db_dir" "$pass_file" "$STORE_TMP_DIR"; then
          cleanup_new_entry "$writer" "$db_dir" "$pass_file" "$STORE_TMP_DIR" || true
          fail_store "Could not verify certificate installation in: $db_dir"
          return 1
        fi
        if [ "$INSPECT_TARGET_EXACT" -ne 1 ] || [ -n "$INSPECT_CONFLICT" ] || [ "$INSPECT_TRUST_MISMATCH" -ne 0 ]; then
          cleanup_new_entry "$writer" "$db_dir" "$pass_file" "$STORE_TMP_DIR" || true
          fail_store "Certificate verification failed in: $db_dir"
          return 1
        fi
        if ! release_store_tmp; then
          return 1
        fi
        echo "[+] installed and verified in: $db_dir"
        return 0
      }

      declare -A SEEN_DIR_IDS=()

      store_dir_identity() {
        local dir="$1"
        local id
        if ! id="$(stat -c '%d:%i' -- "$dir" 2>/dev/null)" || [ -z "$id" ]; then
          return 1
        fi
        printf '%s\n' "$id"
        return 0
      }

      validate_store_leaf() {
        local path="$1"
        local leaf="$2"
        local dir="$3"
        if [ -L "$path" ]; then
          echo "[-] Refusing symlinked NSS $leaf in: $dir" >&2
          return 1
        fi
        if [ ! -f "$path" ]; then
          echo "[-] NSS $leaf is not a regular file in: $dir" >&2
          return 1
        fi
        if [ ! -O "$path" ]; then
          echo "[-] NSS $leaf is not owned by the current user in: $dir" >&2
          return 1
        fi
        return 0
      }

      validate_optional_store_leaf() {
        local path="$1"
        local leaf="$2"
        local dir="$3"
        if [ -e "$path" ] || [ -L "$path" ]; then
          validate_store_leaf "$path" "$leaf" "$dir" || return 1
        fi
        return 0
      }

      process_sql_store() {
        local db_dir="$1"
        local id
        if [ -L "$db_dir" ] || [ ! -d "$db_dir" ] || [ ! -O "$db_dir" ]; then
          echo "[-] Invalid NSS database directory: $db_dir" >&2
          return 1
        fi
        if ! id="$(store_dir_identity "$db_dir")"; then
          echo "[-] Failed to identify NSS database directory: $db_dir" >&2
          return 1
        fi
        if [ -n "''${SEEN_DIR_IDS[$id]+x}" ]; then
          return 0
        fi
        SEEN_DIR_IDS["$id"]=1
        if ! validate_store_leaf "$db_dir/cert9.db" "cert9.db" "$db_dir"; then
          return 1
        fi
        if ! validate_optional_store_leaf "$db_dir/cert8.db" "cert8.db" "$db_dir"; then
          return 1
        fi
        if ! validate_optional_store_leaf "$db_dir/key4.db" "key4.db" "$db_dir"; then
          return 1
        fi
        SQL_TARGET_COUNT=$((SQL_TARGET_COUNT + 1))
        if ! install_cert "$db_dir"; then
          return 1
        fi
        return 0
      }

      process_dbm_candidate() {
        local db_dir="$1"
        local id cert9
        if [ -L "$db_dir" ] || [ ! -d "$db_dir" ] || [ ! -O "$db_dir" ]; then
          echo "[-] Invalid NSS database directory: $db_dir" >&2
          return 1
        fi
        if ! id="$(store_dir_identity "$db_dir")"; then
          echo "[-] Failed to identify NSS database directory: $db_dir" >&2
          return 1
        fi
        if [ -n "''${SEEN_DIR_IDS[$id]+x}" ]; then
          return 0
        fi
        cert9="$db_dir/cert9.db"
        if [ -L "$cert9" ]; then
          echo "[-] Refusing symlinked NSS cert9.db in: $db_dir" >&2
          return 1
        fi
        if [ -e "$cert9" ] && [ ! -f "$cert9" ]; then
          echo "[-] NSS cert9.db is not a regular file in: $db_dir" >&2
          return 1
        fi
        if [ -f "$cert9" ]; then
          process_sql_store "$db_dir" || return 1
          return 0
        fi
        if [ -L "$db_dir/cert8.db" ] || [ ! -f "$db_dir/cert8.db" ]; then
          return 0
        fi
        if [ ! -O "$db_dir/cert8.db" ]; then
          echo "[-] NSS cert8.db is not owned by the current user in: $db_dir" >&2
          return 1
        fi
        SEEN_DIR_IDS["$id"]=1
        echo "[*] Legacy NSS DBM database is unsupported; skipping." >&2
        return 0
      }

      process_pki_store() {
        local dir="$HOME/.pki/nssdb"
        local id leaf path
        if [ -L "$dir" ]; then
          echo "[*] Skipping symlinked NSS database directory: $dir" >&2
          return 0
        fi
        if [ ! -e "$dir" ]; then
          return 0
        fi
        if [ ! -d "$dir" ]; then
          echo "[*] Skipping non-directory NSS database path: $dir" >&2
          return 0
        fi
        if [ ! -O "$dir" ]; then
          echo "[-] NSS database directory is not owned by the current user: $dir" >&2
          return 1
        fi
        if ! id="$(store_dir_identity "$dir")"; then
          echo "[-] Failed to identify NSS database directory: $dir" >&2
          return 1
        fi
        if [ -n "''${SEEN_DIR_IDS[$id]+x}" ]; then
          return 0
        fi
        for leaf in cert9.db cert8.db key4.db; do
          path="$dir/$leaf"
          if [ -e "$path" ] || [ -L "$path" ]; then
            if ! validate_store_leaf "$path" "$leaf" "$dir"; then
              return 1
            fi
          fi
        done
        if [ -f "$dir/cert9.db" ]; then
          process_sql_store "$dir" || return 1
          return 0
        fi
        if [ -f "$dir/cert8.db" ]; then
          SEEN_DIR_IDS["$id"]=1
          echo "[*] Legacy NSS DBM database is unsupported; skipping." >&2
          return 0
        fi
        return 0
      }

      scan_firefox_root() {
        local root="$1"
        local scan_file cert_db db_dir
        local -a entries=()
        if [ -L "$root" ]; then
          echo "[*] Skipping symlinked Firefox profile root: $root" >&2
          return 0
        fi
        if [ ! -e "$root" ]; then
          return 0
        fi
        if [ ! -d "$root" ]; then
          echo "[*] Skipping non-directory Firefox profile root: $root" >&2
          return 0
        fi

        if ! scan_file="$(mktemp "$CA_TMP_DIR/scan-cert9.XXXXXX")"; then
          echo "[-] Failed to create profile scan file" >&2
          return 1
        fi
        if ! find "$root" -type f -name cert9.db -print0 > "$scan_file" 2>/dev/null; then
          echo "[-] Failed to traverse Firefox profile root: $root" >&2
          rm -f -- "$scan_file" >/dev/null 2>&1 || true
          return 1
        fi
        if ! mapfile -d $'\0' -t entries < "$scan_file"; then
          echo "[-] Failed to read Firefox profile scan for: $root" >&2
          rm -f -- "$scan_file" >/dev/null 2>&1 || true
          return 1
        fi
        rm -f -- "$scan_file" >/dev/null 2>&1 || true
        for cert_db in "''${entries[@]}"; do
          if [ -z "$cert_db" ]; then
            continue
          fi
          if [ ! -L "$cert_db" ] && [ -f "$cert_db" ]; then
            db_dir="''${cert_db%/cert9.db}"
            if ! process_sql_store "$db_dir"; then
              status=1
            fi
          fi
        done

        if ! scan_file="$(mktemp "$CA_TMP_DIR/scan-cert8.XXXXXX")"; then
          echo "[-] Failed to create profile scan file" >&2
          return 1
        fi
        if ! find "$root" -type f -name cert8.db -print0 > "$scan_file" 2>/dev/null; then
          echo "[-] Failed to traverse Firefox profile root: $root" >&2
          rm -f -- "$scan_file" >/dev/null 2>&1 || true
          return 1
        fi
        entries=()
        if ! mapfile -d $'\0' -t entries < "$scan_file"; then
          echo "[-] Failed to read Firefox profile scan for: $root" >&2
          rm -f -- "$scan_file" >/dev/null 2>&1 || true
          return 1
        fi
        rm -f -- "$scan_file" >/dev/null 2>&1 || true
        for cert_db in "''${entries[@]}"; do
          if [ -z "$cert_db" ]; then
            continue
          fi
          if [ ! -L "$cert_db" ] && [ -f "$cert_db" ]; then
            db_dir="''${cert_db%/cert8.db}"
            if ! process_dbm_candidate "$db_dir"; then
              status=1
            fi
          fi
        done
        return 0
      }

      if [ -L "$CERT_FILE" ] || [ ! -f "$CERT_FILE" ]; then
        echo "[-] Root certificate is not a regular file: $CERT_FILE" >&2
        exit 1
      fi
      if ! "$OPENSSL" x509 -inform DER -in "$CERT_FILE" -noout >/dev/null 2>&1; then
        echo "[-] Invalid DER root certificate: $CERT_FILE" >&2
        exit 1
      fi
      if ! CA_TMP_DIR="$(create_private_dir)"; then
        exit 1
      fi
      CERT_SNAPSHOT="$CA_TMP_DIR/root.der"
      if ! cp -- "$CERT_FILE" "$CERT_SNAPSHOT"; then
        echo "[-] Failed to snapshot root certificate: $CERT_FILE" >&2
        exit 1
      fi
      if [ -L "$CERT_SNAPSHOT" ] || [ ! -f "$CERT_SNAPSHOT" ] || [ ! -O "$CERT_SNAPSHOT" ]; then
        echo "[-] Invalid root certificate snapshot: $CERT_SNAPSHOT" >&2
        exit 1
      fi
      if ! chmod 600 "$CERT_SNAPSHOT"; then
        echo "[-] Failed to set permissions on root certificate snapshot: $CERT_SNAPSHOT" >&2
        exit 1
      fi
      if ! "$OPENSSL" x509 -inform DER -in "$CERT_SNAPSHOT" -noout >/dev/null 2>&1; then
        echo "[-] Invalid DER root certificate snapshot: $CERT_FILE" >&2
        exit 1
      fi
      if ! CERT_FP="$(sha256_file "$CERT_SNAPSHOT")"; then
        echo "[-] Failed to hash root certificate: $CERT_FILE" >&2
        exit 1
      fi

      status=0
      XDG_BASE="$(xdg_config_base)"
      if ! scan_firefox_root "$XDG_BASE/mozilla/firefox"; then
        status=1
      fi
      if ! scan_firefox_root "$HOME/.mozilla/firefox"; then
        status=1
      fi
      if ! process_pki_store; then
        status=1
      fi

      if [ "$SQL_TARGET_COUNT" -eq 0 ]; then
        echo "[-] No supported NSS databases found" >&2
        status=1
      fi

      exit "$status"
    fi
  '';

  autofirmaBin = buildFHSEnv {
    name = "autofirma";
    targetPkgs = fhsTargetPkgs;
    # An empty /opt in the rootfs suppresses the automatic host /opt bind.
    # FHS is a compatibility environment, not an isolation boundary.
    extraBuildCommands = "mkdir -p $out/opt";
    runScript = autofirmaRun;
  };

  autofirmaSetupBin = buildFHSEnv {
    name = "autofirma-setup";
    targetPkgs = fhsTargetPkgs;
    extraBuildCommands = "mkdir -p $out/opt";
    runScript = autofirmaSetupRun;
  };

  desktopItem = makeDesktopItem {
    name = "autofirma";
    desktopName = "AutoFirma";
    genericName = "Herramienta de firma electrónica";
    comment = "Cliente de firma electrónica del Gobierno de España";
    exec = "${autofirmaBin}/bin/autofirma %u";
    icon = "${autofirmaJars}/lib/Autofirma/Autofirma.png";
    mimeTypes = [ "x-scheme-handler/afirma" ];
    categories = [ "Office" ];
    startupNotify = true;
    startupWMClass = "autofirma";
    extraConfig = {
      "Name[es_ES]" = "AutoFirma";
    };
  };

  autofirma = symlinkJoin {
    pname = "autofirma";
    inherit version;
    paths = [
      autofirmaBin
      autofirmaSetupBin
      desktopItem
    ];

    strictDeps = true;
    __structuredAttrs = true;

    postBuild = ''
      install -Dm0644 ${autofirmaJars}/share/doc/autofirma/copyright $out/share/doc/autofirma/copyright
      install -Dm0644 ${autofirmaJars}/share/doc/autofirma/copyright.control $out/share/doc/autofirma/copyright.control
      install -Dm0644 ${autofirmaJars}/share/doc/autofirma/gpl-2.0.txt $out/share/doc/autofirma/gpl-2.0.txt
      install -Dm0644 ${autofirmaJars}/share/doc/autofirma/eupl-1.1.txt $out/share/doc/autofirma/eupl-1.1.txt
    '';

    passthru.tests = {
      smoke = runCommand "autofirma-smoke-test" { } ''
        test -x ${autofirma}/bin/autofirma
        test -x ${autofirma}/bin/autofirma-setup
        test -f ${autofirma}/share/applications/autofirma.desktop
        touch $out
      '';
      installed = callPackage ./tests/installed.nix { inherit autofirma; };
      shellcheck = callPackage ./tests/shellcheck.nix {
        inherit autofirmaRun autofirmaSetupRun;
      };
      wrapper-contracts = callPackage ./tests/wrapper-contracts.nix {
        inherit
          autofirmaJars
          autofirmaRun
          autofirmaSetupRun
          version
          ;
      };
      trust = callPackage ./tests/trust.nix {
        inherit
          autofirmaJars
          autofirmaSetupRun
          version
          ;
      };
      nss-provider = callPackage ./tests/nss-provider.nix { inherit autofirmaJars; };
      profiles = callPackage ./tests/profiles.nix { inherit autofirmaJars; };
    };

    meta = {
      description = "Spanish government electronic signature application";
      homepage = "https://firmaelectronica.gob.es/Home/Descargas.html";
      license = lib.licenses.OR [
        lib.licenses.gpl2Plus
        lib.licenses.eupl11
      ];
      platforms = [ "x86_64-linux" ];
      sourceProvenance = with lib.sourceTypes; [
        binaryBytecode
        binaryNativeCode
      ];
      mainProgram = "autofirma";
      maintainers = with lib.maintainers; [ vendul0g ];
    };
  };
in
autofirma
