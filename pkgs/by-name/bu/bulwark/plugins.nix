{
  lib,
  stdenvNoCC,
  buildNpmPackage,
  fetchFromCodeberg,
  fetchFromGitHub,
  fetchzip,
  nix-update,
  nix-update-script,
  writeShellScript,
  curl,
  jq,
  coreutils,
}:
let
  # Store bundles ship a prebuilt index.js. Source checkouts (with
  # npmDepsHash) need to be built with npm first.
  mkBulwarkPlugin =
    f:
    let
      fromSource = (lib.fix f) ? npmDepsHash;
      builder = if fromSource then buildNpmPackage else stdenvNoCC.mkDerivation;
    in
    builder (
      finalAttrs:
      let
        attrs = f finalAttrs;
      in
      attrs
      // rec {
        pluginName = lib.removePrefix "bulwark-plugin-" attrs.pname;

        strictDeps = true;

        configurePhase = ''
          # Merge optionalPermissions with permissions
          ${jq}/bin/jq -c '.permissions=.permissions + .optionalPermissions | del(.optionalPermissions)' manifest.json > merged.json
          mv merged.json manifest.json
        '';

        installPhase = ''
          runHook preInstall

          install -Dm644 -t $out manifest.json ${if fromSource then "dist/" else ""}index.js
          if [ -d media ]; then
            cp -r media $out/
          fi

          runHook postInstall
        '';

        # nix-update cannot discover versions on the extension store, so ask
        # its API for the latest one and let nix-update fix the hashes.
        passthru.updateScript =
          if fromSource then
            nix-update-script { }
          else
            writeShellScript "update-${attrs.pname}" ''
              set -euo pipefail
              version=$(${lib.getExe curl} -sSf https://extensions.bulwarkmail.org/api/v1/extension/${pluginName} \
                | ${lib.getExe jq} -r '.data.versions[].version' \
                | ${coreutils}/bin/sort -V | ${coreutils}/bin/tail -n1)
              exec ${lib.getExe nix-update} bulwark-plugins.${pluginName} --version="$version"
            '';
      }
    );
in
{

  inherit mkBulwarkPlugin;

  ai-assistant = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-ai-assistant";
    version = "2.6.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "ai-assistant@${finalAttrs.version}";
      hash = "sha256-jEllVBefriBlaJw0a4KnvIIg6tAQ+AW0jhSlxKJ4jFY=";
    };
    sourceRoot = "${finalAttrs.src.name}/ai-assistant";
    npmDepsHash = "sha256-abu4tBKKwDM2PAUsCHoYBFUa/1x5wfRenj6vKu+AKow=";
    meta = {
      description = "Write, rewrite, translate and proofread emails, and summarise messages, with an OpenAI-compatible service (OpenAI, Ollama, ...) or Anthropic";
      homepage = "https://extensions.bulwarkmail.org/extension/ai-assistant";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  auto-tag = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-auto-tag";
    version = "1.4.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "auto-tag@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/auto-tag";
    npmDepsHash = "sha256-BYhQxlKmUjcmzrQYn1d/PKPuGfnZHNpFHi+o4OOfKEI=";
    meta = {
      description = "Automatically tags incoming emails based on configurable rules";
      homepage = "https://extensions.bulwarkmail.org/extension/auto-tag";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  birthdays = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-birthdays";
    version = "1.2.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "birthdays@${finalAttrs.version}";
      hash = "sha256-WM6Lcm7g5MNgYZjUj8mX3afp/vwbqdrYhWLXo3lj6q8=";
    };
    sourceRoot = "${finalAttrs.src.name}/birthdays";
    npmDepsHash = "sha256-86xkDavImsAfwhTmmw3iJQPyZsUrYtzlS8apouiXq20=";
    meta = {
      description = "Upcoming birthdays from your contacts in the sidebar, reminders on the day and a few days before, a quick birthday greeting and, if you like, birthday events in your calendar";
      homepage = "https://extensions.bulwarkmail.org/extension/birthdays";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  calendar-agenda = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-calendar-agenda";
    version = "1.5.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "calendar-agenda@${finalAttrs.version}";
      hash = "sha256-diccBMMH3KB/jvQA4R1ZWFW7gdPs/wu9lOMDwWG62+g=";
    };
    sourceRoot = "${finalAttrs.src.name}/calendar-agenda";
    npmDepsHash = "sha256-ufBbbHup+Eg5HZ8nSDoUsNa+nWGzXQRvJXJJejUzBfg=";
    meta = {
      description = "Shows an agenda of your upcoming calendar events in the sidebar";
      homepage = "https://extensions.bulwarkmail.org/extension/calendar-agenda";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  calendar-true-end-to-end = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-calendar-true-end-to-end";
    version = "1.1.1";
    src = fetchFromGitHub {
      owner = "paulhenry46";
      repo = "calendar-plugin";
      tag = finalAttrs.version;
      hash = "sha256-ZgtmORIkUGIkl6QqRl10CQuvnZ6irxnKTsp8BjBuHMQ=";
    };
    npmDepsHash = "sha256-DEseFrdLlY+0V5VgodC58reLH9foPTqVsltX1LtqU8w=";
    meta = {
      description = "End-to-end Calendar for webmail: Encrypts and decrypts calendar events using the keys you use for emails";
      homepage = "https://extensions.bulwarkmail.org/extension/calendar-true-end-to-end";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  category-tabs = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-category-tabs";
    version = "1.2.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "category-tabs@${finalAttrs.version}";
      hash = "sha256-OTW8Qu+1CINv+CN7SJ3VG09T2ySXN7RZN3d97HLcxew=";
    };
    sourceRoot = "${finalAttrs.src.name}/category-tabs";
    npmDepsHash = "sha256-5T5rjivln/xQ1zNOfMDFvpyKVsDcDru8pdPDjdlCrLQ=";
    meta = {
      description = "Gmail-style inbox tabs (Primary / Social / Promotions / Updates) for Bulwark's message list";
      homepage = "https://extensions.bulwarkmail.org/extension/category-tabs";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  email-stats = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-email-stats";
    version = "1.4.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "email-stats@${finalAttrs.version}";
      hash = "sha256-WM6Lcm7g5MNgYZjUj8mX3afp/vwbqdrYhWLXo3lj6q8=";
    };
    sourceRoot = "${finalAttrs.src.name}/email-stats";
    npmDepsHash = "sha256-1Q+u+Ai5xdQtnjk8xvzTy5atYASkK6KYlDO90TsZR3A=";
    meta = {
      description = "Sidebar section showing email activity statistics";
      homepage = "https://extensions.bulwarkmail.org/extension/email-stats";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  email-to-task = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-email-to-task";
    version = "1.3.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "email-to-task@${finalAttrs.version}";
      hash = "sha256-diccBMMH3KB/jvQA4R1ZWFW7gdPs/wu9lOMDwWG62+g=";
    };
    sourceRoot = "${finalAttrs.src.name}/email-to-task";
    npmDepsHash = "sha256-nP8da1IAwMfeBhokMMbVpKTaswlHfWf7U0sWm9lruVM=";
    meta = {
      description = "Turn a message into a task in Bulwark's own tasks, Vikunja, Todoist or a CalDAV task list, with a link back to the message and a due date taken from the text";
      homepage = "https://extensions.bulwarkmail.org/extension/email-to-task";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  external-link-warning = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-external-link-warning";
    version = "2.1.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "external-link-warning@${finalAttrs.version}";
      hash = "sha256-jEllVBefriBlaJw0a4KnvIIg6tAQ+AW0jhSlxKJ4jFY=";
    };
    sourceRoot = "${finalAttrs.src.name}/external-link-warning";
    npmDepsHash = "sha256-a1YFNy5imD5oQ0HrAMu14Qbiw/XRsegGqsaN/oqm4MA=";
    meta = {
      description = "Warns before opening external links to unknown domains";
      homepage = "https://extensions.bulwarkmail.org/extension/external-link-warning";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  external-mail-warning = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-external-mail-warning";
    version = "1.7.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "external-mail-warning@${finalAttrs.version}";
      hash = "sha256-jEllVBefriBlaJw0a4KnvIIg6tAQ+AW0jhSlxKJ4jFY=";
    };
    sourceRoot = "${finalAttrs.src.name}/external-mail-warning";
    npmDepsHash = "sha256-N0GWUFfkj6yU/1761M9L04ktRpoBkxg3T1W4IJ1j7Pc=";
    meta = {
      description = "Warns before sending email to recipients outside your safe-domain list";
      homepage = "https://extensions.bulwarkmail.org/extension/external-mail-warning";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  external-recipient-warning = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-external-recipient-warning";
    version = "1.1.1";
    src = fetchzip {
      url = "https://extensions.bulwarkmail.org/api/v1/bundle/external-recipient-warning/${finalAttrs.version}";
      hash = "sha256-VpDlaYj8LQqlMnLZrkfmta+siUf6lzhoqzUiI4cksiU=";
      extension = "zip";
      stripRoot = false;
    };
    meta = {
      description = "Warns before sending email to recipients outside your safe-domain list, and flags incoming messages from external senders with a banner";
      homepage = "https://extensions.bulwarkmail.org/extension/external-recipient-warning";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  e-invoice = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-e-invoice";
    version = "1.1.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "e-invoice@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/e-invoice";
    npmDepsHash = "sha256-OJ0oK89+wi42QiFFGvrcKxniJOLWpDHqrewtZ6KHtaI=";
    meta = {
      description = "Shows XRechnung and ZUGFeRD / Factur-X invoices in Bulwark as a readable invoice, and forwards them to your accounting address in one click";
      homepage = "https://extensions.bulwarkmail.org/extension/e-invoice";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  gravatar = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-gravatar";
    version = "1.5.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "gravatar@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/gravatar";
    npmDepsHash = "sha256-28vlaZnyH1Y5BMpuGpFbfn+FZrK/sVAOOEj8cExiIhM=";
    meta = {
      description = "Resolves Gravatar profile pictures for email contacts via the avatar transform hook";
      homepage = "https://extensions.bulwarkmail.org/extension/gravatar";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  immich = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-immich";
    version = "1.1.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "immich@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/immich";
    npmDepsHash = "sha256-IeNFMqaj6cPbKNKVUEwGQUdtzSoF+yBEQXgC1Rf85/8=";
    meta = {
      description = "Attach photos and videos from your Immich library to the message you are writing, and save photos and videos you receive to Immich";
      homepage = "https://extensions.bulwarkmail.org/extension/immich";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  impersonation-notice = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-impersonation-notice";
    version = "1.6.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "impersonation-notice@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/impersonation-notice";
    npmDepsHash = "sha256-mcfIiSM8+k12ZOVfL5mrxnLURWsbVDf+bEQa3ceVg4g=";
    meta = {
      description = "Shows a persistent top-of-app banner when the active session is a Stalwart master-user impersonation";
      homepage = "https://extensions.bulwarkmail.org/extension/impersonation-notice";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  jitsi-meet = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-jitsi-meet";
    version = "1.5.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "jitsi-meet@${finalAttrs.version}";
      hash = "sha256-WM6Lcm7g5MNgYZjUj8mX3afp/vwbqdrYhWLXo3lj6q8=";
    };
    sourceRoot = "${finalAttrs.src.name}/jitsi-meet";
    npmDepsHash = "sha256-+eppD5u0XDbMigkd615OnCqJFymGJA/8HzdD/x7h1ek=";
    meta = {
      description = "Adds a 'Add Jitsi Meeting' button to calendar events";
      homepage = "https://extensions.bulwarkmail.org/extension/jitsi-meet";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  languagetool = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-languagetool";
    version = "1.1.2";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "languagetool@${finalAttrs.version}";
      hash = "sha256-diccBMMH3KB/jvQA4R1ZWFW7gdPs/wu9lOMDwWG62+g=";
    };
    sourceRoot = "${finalAttrs.src.name}/languagetool";
    npmDepsHash = "sha256-L75dCTYMehahtx63EvshALYGa/S7l8Jy9npkV7MTtlM=";
    meta = {
      description = "Underlines spelling, grammar and style mistakes while you write, with suggestions to fix them";
      homepage = "https://extensions.bulwarkmail.org/extension/languagetool";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  libravatar = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-libravatar";
    version = "1.0.0";
    src = fetchzip {
      url = "https://extensions.bulwarkmail.org/api/v1/bundle/libravatar/${finalAttrs.version}";
      hash = "sha256-R0AfJJv6IjeFyFUN4L4JA25VvrkLYb1FFAo5IMqxQzU=";
      extension = "zip";
      stripRoot = false;
    };
    meta = {
      description = "Resolves Libravatar profile pictures for email contacts via the avatar transform hook";
      homepage = "https://extensions.bulwarkmail.org/extension/libravatar";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  mail-cleanup = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-mail-cleanup";
    version = "1.1.1";
    src = fetchFromCodeberg {
      owner = "excubitor";
      repo = "bulwark-mail-cleanup";
      tag = "v${finalAttrs.version}";
      hash = "sha256-ldHrLzUuNUQ8OyhRu4JUxYZWc8Pll9axP3/X0ozlpNg=";
    };
    npmDepsHash = "sha256-CJgWlwQYBFZhlYJjSowUJ7BklwENmZK0CnH+OFWin1E=";
    meta = {
      description = "Outlook-style Sweep for Bulwark Mail: clean up a sender’s messages after N Days, until now and from now on";
      homepage = "https://extensions.bulwarkmail.org/extension/mail-cleanup";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  nextcloud = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-nextcloud";
    version = "1.4.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "nextcloud@${finalAttrs.version}";
      hash = "sha256-diccBMMH3KB/jvQA4R1ZWFW7gdPs/wu9lOMDwWG62+g=";
    };
    sourceRoot = "${finalAttrs.src.name}/nextcloud";
    npmDepsHash = "sha256-KkqUL0S48RbcyU2LtUGeIjp6lgs9msKqLbghVoPI9RY=";
    meta = {
      description = "Connect your Nextcloud: attach files from it, send large files as share links, and save attachments and messages to it";
      homepage = "https://extensions.bulwarkmail.org/extension/nextcloud";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  openpgp = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-openpgp";
    version = "1.1.6";
    src = fetchFromGitHub {
      owner = "samuelmiller36";
      repo = "bulwark-gpg";
      tag = "v${finalAttrs.version}";
      hash = "sha256-/n5FroXla8MvkVZJvPDIZcxm498hIInCJRIbAt9/LMQ=";
    };
    npmDepsHash = "sha256-rIPl4HIETiZjnfDwORf/lauqN/nbVjLy0a29nm3+bHo=";
    meta = {
      description = "End-to-end OpenPGP (GnuPG-compatible) for webmail";
      homepage = "https://github.com/samuelmiller36/bulwark-gpg";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  outlook-style-headers = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-outlook-style-headers";
    version = "1.3.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "outlook-style-headers@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/outlook-style-headers";
    npmDepsHash = "sha256-e/ro7xEL2dDQop208aiB3Y0AH+uLVWarBoe2oj6VwiQ=";
    meta = {
      description = "Replaces the default reply/forward quote header with an Outlook-style From / Sent / To / Cc / Subject block";
      homepage = "https://extensions.bulwarkmail.org/extension/outlook-style-headers";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  paperless = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-paperless";
    version = "1.4.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "paperless@${finalAttrs.version}";
      hash = "sha256-diccBMMH3KB/jvQA4R1ZWFW7gdPs/wu9lOMDwWG62+g=";
    };
    sourceRoot = "${finalAttrs.src.name}/paperless";
    npmDepsHash = "sha256-xjmDHCe+is9RA+JA+idYheZ+VDcYgHzBJrdOKfF7uVc=";
    meta = {
      description = "Send attachments and messages to Paperless-ngx, find your documents there and attach them to new mail";
      homepage = "https://extensions.bulwarkmail.org/extension/paperless";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  papra = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-papra";
    version = "1.1.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "papra@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/papra";
    npmDepsHash = "sha256-+tbJzmd08lH0PN26L8N18jD7YiDLOyrXeBefVKzrJO0=";
    meta = {
      description = "Send attachments and messages to Paperless-ngx, find your documents there and attach them to new mail";
      homepage = "https://extensions.bulwarkmail.org/extension/papra";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  parcels = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-parcels";
    version = "1.3.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "parcels@${finalAttrs.version}";
      hash = "sha256-WM6Lcm7g5MNgYZjUj8mX3afp/vwbqdrYhWLXo3lj6q8=";
    };
    sourceRoot = "${finalAttrs.src.name}/parcels";
    npmDepsHash = "sha256-l18D3S+L2tD4UhVmpA/SAmDDwd32oqRffzXejm2iBYw=";
    meta = {
      description = "Finds tracking numbers in your mail, shows where each parcel is and tells you when its status changes";
      homepage = "https://extensions.bulwarkmail.org/extension/parcels";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  pgp-true-end-to-end = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-pgp-true-end-to-end";
    version = "2.1.0";
    src = fetchFromGitHub {
      owner = "paulhenry46";
      repo = "pgp-plugin";
      tag = finalAttrs.version;
      hash = "sha256-M4FngMZMuY5jAGtpTFsoZCE4SlsyFk+tiyZlJx0Mmq0=";
    };
    npmDepsHash = "sha256-+C7Rgl5VdHW42BGXC+Bfab2AFJ9QC/4W3ZHqureYLbE=";
    meta = {
      description = "End-to-end OpenPGP for webmail";
      homepage = "https://github.com/paulhenry46/pgp-plugin";
      license = lib.licenses.gpl3Plus;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  quick-notes = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-quick-notes";
    version = "1.4.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "quick-notes@${finalAttrs.version}";
      hash = "sha256-WM6Lcm7g5MNgYZjUj8mX3afp/vwbqdrYhWLXo3lj6q8=";
    };
    sourceRoot = "${finalAttrs.src.name}/quick-notes";
    npmDepsHash = "sha256-blzd/soL4EmbjNsi1NApVsq6+Q4JSKb05twlGO9MIIs=";
    meta = {
      description = "Per-email sticky notes in the sidebar — jot notes while reading emails";
      homepage = "https://extensions.bulwarkmail.org/extension/quick-notes";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  reply-all-guardrail = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-reply-all-guardrail";
    version = "1.4.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "reply-all-guardrail@${finalAttrs.version}";
      hash = "sha256-jEllVBefriBlaJw0a4KnvIIg6tAQ+AW0jhSlxKJ4jFY=";
    };
    sourceRoot = "${finalAttrs.src.name}/reply-all-guardrail";
    npmDepsHash = "sha256-Xvc+ZwdYRlztQuWD+5xmz/324/Ff2mcrF2UPVQQ3Db8=";
    meta = {
      description = "Asks for confirmation before reply-all (and optionally before any send) when the recipient count crosses a threshold";
      homepage = "https://extensions.bulwarkmail.org/extension/reply-all-guardrail";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  send-checks = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-send-checks";
    version = "1.1.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "send-checks@${finalAttrs.version}";
      hash = "sha256-jEllVBefriBlaJw0a4KnvIIg6tAQ+AW0jhSlxKJ4jFY=";
    };
    sourceRoot = "${finalAttrs.src.name}/send-checks";
    npmDepsHash = "sha256-nqfH/UBwoMSCBYuJ6knET/g5m7KQJpUR7tzU5gn69yA=";
    meta = {
      description = "Checks a message before it is sent: IBANs, payment card numbers, keywords and your own patterns in the subject, text and text attachments, and attachment types and sizes";
      homepage = "https://extensions.bulwarkmail.org/extension/send-checks";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  smime = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-smime";
    version = "1.8.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "smime@${finalAttrs.version}";
      hash = "sha256-diccBMMH3KB/jvQA4R1ZWFW7gdPs/wu9lOMDwWG62+g=";
    };
    sourceRoot = "${finalAttrs.src.name}/smime";
    npmDepsHash = "sha256-yKaaFxB+lcN+2Gna9+f6vN74a8AZyWfi8WeJez3FEm0=";
    meta = {
      description = "End-to-end S/MIME for webmail";
      homepage = "https://extensions.bulwarkmail.org/extension/smime";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  snooze = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-snooze";
    version = "0.1.4";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "snooze@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/snooze";
    npmDepsHash = "sha256-kE15MmVOEwNTgScFLoQ1osPpjka2MfL9SMkS0irp+H4=";
    meta = {
      description = "Put a message aside until a date and time";
      homepage = "https://extensions.bulwarkmail.org/extension/snooze";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  spam-score = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-spam-score";
    version = "1.2.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "spam-score@${finalAttrs.version}";
      hash = "sha256-gSnaBs7BNu5qnnlS0HRI6AJ2m4PSQN1wIvjoyqbvjTw=";
    };
    sourceRoot = "${finalAttrs.src.name}/spam-score";
    npmDepsHash = "sha256-8KlwX9Js6OgyD4Se+pEHWSKaEkf9ZPpbF0oNqbwwSSE=";
    meta = {
      description = "Adds a Spam Analysis section to a message's \"More details\" panel";
      homepage = "https://extensions.bulwarkmail.org/extension/spam-score";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  team-inbox = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-team-inbox";
    version = "1.1.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "team-inbox@${finalAttrs.version}";
      hash = "sha256-jEllVBefriBlaJw0a4KnvIIg6tAQ+AW0jhSlxKJ4jFY=";
    };
    sourceRoot = "${finalAttrs.src.name}/team-inbox";
    npmDepsHash = "sha256-PIk83f3NieXk3gtY7fvufIyP40VlO04kNH9eoEakRvg=";
    meta = {
      description = "Assign messages in a team mailbox (a Stalwart group account) to a member and mark them done";
      homepage = "https://extensions.bulwarkmail.org/extension/team-inbox";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  timezones = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-timezones";
    version = "1.2.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "timezones@${finalAttrs.version}";
      hash = "sha256-diccBMMH3KB/jvQA4R1ZWFW7gdPs/wu9lOMDwWG62+g=";
    };
    sourceRoot = "${finalAttrs.src.name}/timezones";
    npmDepsHash = "sha256-/woR6rRkzMM+OKWUBjepwYY1QHxqRzMOsUhs44UQQlo=";
    meta = {
      description = "Shows the time where the people you write to are";
      homepage = "https://extensions.bulwarkmail.org/extension/timezones";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  translate = mkBulwarkPlugin (finalAttrs: {
    pname = "bulwark-plugin-translate";
    version = "1.6.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "plugins";
      tag = "translate@${finalAttrs.version}";
      hash = "sha256-WM6Lcm7g5MNgYZjUj8mX3afp/vwbqdrYhWLXo3lj6q8=";
    };
    sourceRoot = "${finalAttrs.src.name}/translate";
    npmDepsHash = "sha256-JgNmJcHC2du3/iXl5g2eZaktP6vsYzqBxdaXKVMBLX8=";
    meta = {
      description = "Translate received emails into your preferred language using a free public translation API (MyMemory by default, LibreTranslate optional)";
      homepage = "https://extensions.bulwarkmail.org/extension/translate";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
}
