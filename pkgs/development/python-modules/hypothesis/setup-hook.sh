hypothesisActivateProfileForCI() {
    export CI=1
}

preCheckHooks+=(hypothesisActivateProfileForCI)
preInstallCheckHooks+=(hypothesisActivateProfileForCI)
