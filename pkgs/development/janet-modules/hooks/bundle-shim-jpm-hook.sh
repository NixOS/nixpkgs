# shellcheck shell=bash

janetBundleShimJpmHook() {
  echo "Executing janetBundleShimJpmHook"

  export JANET_PATH="@spork@/lib/janet${JANET_PATH:+:$JANET_PATH}"

  mkdir -p bundle

  cat << EOF > bundle/info.jdn
{:name "$pname"}
EOF

  cat << EOF > bundle/init.janet
(use spork/declare-cc)
(dofile "project.janet" :env (jpm-shim-env))
EOF

  echo "Finished janetBundleShimJpmHook"
}

postPatchHooks+=(janetBundleShimJpmHook)
