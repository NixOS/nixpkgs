# The Darwin sandbox refuses loopback connections made through the IPv4-mapped
# IPv6 sockets that Java opens by default, which breaks the connection of the
# Gradle client to its daemon and of test workers to the build.
gradleDarwinConfigureHook() {
    export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:+$JAVA_TOOL_OPTIONS }-Djava.net.preferIPv4Stack=true"
    gradleFlagsArray+=(--init-script @init_script_darwin@)
}

preConfigureHooks=(gradleDarwinConfigureHook "${preConfigureHooks[@]}")
