config_template="$1"
registration_file="$2"
executable="$3"
schema="$4"
secret_prefix="$5"
rate_limited="$6"
legacy_registration="$7"
registration_group="$8"
legacy_sender="$9"

umask 0077
state_dir=$PWD
stage=$(mktemp -d "$state_dir/.stage.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cd "$stage"
mautrix-substitute-config "$config_template" config.yaml.tmp "$schema"
mv config.yaml.tmp config.yaml

# Keep the common secret interface independent of the upstream schema.
# shellcheck disable=SC2016
yq -Y \
  --arg schema "$schema" \
  --arg prefix "$secret_prefix" '
  (env["MAUTRIX_" + $prefix + "_BRIDGE_LOGIN_SHARED_SECRET"] // env.MAUTRIX_BRIDGE_LOGIN_SHARED_SECRET) as $secret
  | if ($secret // "") == "" then .
    elif $schema == "bridgev2" then .double_puppet.secrets[.homeserver.domain] = $secret
    else .bridge.login_shared_secret_map[.homeserver.domain] = $secret end
' config.yaml > config.yaml.tmp
mv config.yaml.tmp config.yaml

# Explicit tokens take precedence; otherwise retain the existing registration.
previous_registration=$registration_file
keep_sender=true
if [ ! -f "$previous_registration" ]; then
  previous_registration=$legacy_registration
  # A daemon-writable legacy file is not authoritative for Matrix identity.
  keep_sender=false
fi
if [ -f "$previous_registration" ]; then
  cp "$previous_registration" registration.yaml.old
  if [ "$keep_sender" = false ] && [ -n "$legacy_sender" ]; then
    # shellcheck disable=SC2016
    if ! yq -se --arg sender "$legacy_sender" 'length == 1 and .[0].sender_localpart == $sender' registration.yaml.old >/dev/null; then
      echo "Legacy registration sender does not match legacySenderLocalpart" >&2
      exit 1
    fi
    keep_sender=true
  fi
  # shellcheck disable=SC2016
  yq -sY '
    def configured: . != null and . != "" and . != "generate"
      and . != "This value is generated when generating the registration";
    .[1] as $registration | .[0]
    | if (.appservice.as_token | configured) then . else .appservice.as_token = $registration.as_token end
    | if (.appservice.hs_token | configured) then . else .appservice.hs_token = $registration.hs_token end
  ' config.yaml registration.yaml.old > config.yaml.tmp
  mv config.yaml.tmp config.yaml
else
  echo "{}" > registration.yaml.old
fi

# Registration generation may rewrite the input and rotate its tokens.
cp config.yaml config-registration.yaml
"$executable" --generate-registration \
  --config=config-registration.yaml --registration=registration.yaml.new
# shellcheck disable=SC2016
yq -sY \
  --argjson keep_sender "$keep_sender" \
  --argjson rate_limited "$rate_limited" '
  def configured: . != null and . != "" and . != "generate"
    and . != "This value is generated when generating the registration";
  .[0] as $config | .[1] as $new_reg | .[2] as $old_reg | $new_reg
  | if ($config.appservice.as_token | configured) then .as_token = $config.appservice.as_token else . end
  | if ($config.appservice.hs_token | configured) then .hs_token = $config.appservice.hs_token else . end
  | if $keep_sender and ($old_reg.sender_localpart | type == "string" and length > 0) then .sender_localpart = $old_reg.sender_localpart else . end
  | .rate_limited = $rate_limited
' config.yaml registration.yaml.new registration.yaml.old > registration.yaml.tmp
yq -sY '
  .[0].appservice.as_token = .[1].as_token
  | .[0].appservice.hs_token = .[1].hs_token | .[0]
' config.yaml registration.yaml.tmp > config.yaml.tmp
chgrp "$registration_group" registration.yaml.tmp
chmod 640 config.yaml.tmp registration.yaml.tmp
mv -T config.yaml.tmp "$state_dir/config.yaml"
mv -T registration.yaml.tmp "$registration_file"
