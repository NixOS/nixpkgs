#!@shell@

patchJetBrainsDotnet() {
    local backend="${jetbrainsDotnetBackend:?}" dir

    # Azure Artifacts only enables the MSAL broker on Windows. Drop the
    # unused Linux library to avoid pulling in WebKitGTK and libsoup.
    rm -f "$backend"/linux-*/libmsalruntime.so \
        "$backend"/runtimes/linux-*/native/libmsalruntime.so

    for dir in "$backend"/linux-*; do
        [[ -d "$dir" ]] || continue
        rm -rf "$dir/dotnet"
        ln -s "@dotnet@" "$dir/dotnet"
    done
}

preInstallHooks+=(patchJetBrainsDotnet)
