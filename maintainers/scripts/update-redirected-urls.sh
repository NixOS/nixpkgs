#! /usr/bin/env nix-shell
#! nix-shell -p bash curl ripgrep jq gnused findutils -i bash

set -euxo pipefail

# Possibly also add non-https redirect, but there were non of those when I first
# made this script to test that. Feel free to add it when it is relevant.
curl https://repology.org/api/v1/repository/nix_unstable/problems \
   | jq -r '
       # Escape text from repology before using it into a sed script.
       # A crafted .url/.target must not break out of the substitution
       # to not corrupt the result or possibly inject commands.
       # .url is a basic regex: escape "\", the "@" delimiter and
       # the regex metacharacters.
       # .target is a replacement: escape "\", "@" and "&".
       # A newline cannot be escaped, so entries containing one are skipped.
       def sedre: gsub("(?<c>[\\\\.\\[*^$@])"; "\\\(.c)");
       def sedrepl: gsub("(?<c>[\\\\@&])"; "\\\(.c)");
       .[] | select(.type == "homepage_permanent_https_redirect") | .data
       | select([.url, .target] | all(type == "string" and (test("\n") | not)))
       | "s@\(.url | sedre)@\(.target | sedrepl)@"
     ' \
   | sort | uniq | tee script.sed
find -name '*.nix' | xargs -P4 -- sed --sandbox -f script.sed -i
rm script.sed
