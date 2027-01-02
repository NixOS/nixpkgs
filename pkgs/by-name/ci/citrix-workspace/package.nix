{
  lib,
  stdenv,
  requireFile,
  makeWrapper,
  autoPatchelfHook,
  wrapGAppsHook3,
  alsa-lib,
  atk,
  cacert,
  cairo,
  dconf,
  enchant,
  file,
  fontconfig,
  freetype,
  fuse3,
  gdk-pixbuf,
  glib,
  glib-networking,
  gst_all_1,
  gtk3,
  harfbuzzFull,
  heimdal,
  hyphen,
  krb5,
  lcms2,
  libGL,
  libappindicator,
  libcanberra-gtk3,
  libcap,
  libcxx,
  libfaketime,
  libgbm,
  libinput,
  libjpeg8,
  libjson,
  libmanette,
  libnotify,
  libpulseaudio,
  libredirect,
  libseccomp,
  libsecret,
  libsoup_3,
  libvorbis,
  libxml2_13,
  libxslt,
  llvmPackages,
  more,
  nspr,
  nss,
  opencv4,
  pango,
  pcsclite,
  sane-backends,
  speex,
  symlinkJoin,
  systemdLibs,
  tzdata,
  which,
  woff2,
  webkitgtk_4_1,
  libxtst,
  libxscrnsaver,
  libxrender,
  libxmu,
  libxinerama,
  libxfixes,
  libxext,
  libxaw,
  libx11,
  xprop,
  xdpyinfo,
  libxcb,
  zlib,

  extraCerts ? [ ],
}:

let
  gstPackages = [
    gst_all_1.gstreamer
    gst_all_1.gst-libav
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
  ];

  gstPluginPath = lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gstPackages;

  fuse3' = symlinkJoin {
    name = "fuse3-backwards-compat";
    paths = [ (lib.getLib fuse3) ];
    postBuild = ''
      ln -sf $out/lib/libfuse3.so.3.* $out/lib/libfuse3.so.3
    '';
  };

  opencv4' = symlinkJoin {
    name = "opencv4-compat";
    paths = [ opencv4 ];
    postBuild = ''
      for so in ${opencv4}/lib/*.so; do
        ln -s "$so" $out/lib/$(basename "$so").410 || true
      done
    '';
  };

in

stdenv.mkDerivation (finalAttrs: {
  pname = "citrix-workspace";
  version = "26.11.0.103";

  src = requireFile rec {
    name = "linuxx64-${finalAttrs.version}.tar.gz";
    sha256 = "0glkijmz9qivy11dx192g4g5zxy03wk7f6r9z29b149412mm7n73";

    message = ''
      In order to use Citrix Workspace, you need to comply with the Citrix EULA and download
      the 64-bit binaries, .tar.gz from:

      https://www.citrix.com/downloads/workspace-app/linux/workspace-app-for-linux-2611.html

      (if you do not find version ${finalAttrs.version} there, try at
      https://www.citrix.com/downloads/workspace-app/)

      Once you have downloaded the file, please use the following command and re-run the
      installation:

      nix-prefetch-url file://$PWD/${name}
    '';
  };

  dontBuild = true;
  dontConfigure = true;
  strictDeps = true;
  __structuredAttrs = true;
  sourceRoot = ".";
  preferLocalBuild = true;
  passthru.icaroot = "${finalAttrs.finalPackage}/opt/citrix-icaclient";

  nativeBuildInputs = [
    autoPatchelfHook
    file
    libfaketime
    makeWrapper
    more
    which
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    atk
    cairo
    dconf
    enchant
    fontconfig
    freetype
    fuse3'
    gdk-pixbuf
    glib-networking
    gtk3
    harfbuzzFull
    heimdal
    hyphen
    krb5
    lcms2
    libGL
    libcanberra-gtk3
    libcap
    libcxx
    libgbm
    libinput
    libjpeg8
    libjson
    libmanette
    libnotify
    libpulseaudio
    libseccomp
    libsecret
    libsoup_3
    libvorbis
    libxml2_13
    libxslt
    llvmPackages.libunwind
    nspr
    nss
    opencv4'
    pango
    pcsclite
    sane-backends
    speex
    stdenv.cc.cc
    (lib.getLib systemdLibs)
    woff2
    webkitgtk_4_1
    libxscrnsaver
    libxaw
    libxmu
    libxtst
    zlib
  ]
  ++ gstPackages;

  runtimeDependencies = [
    glib
    glib-networking
    libappindicator
    libGL
    pcsclite

    libx11
    libxscrnsaver
    libxext
    libxfixes
    libxinerama
    libxmu
    libxrender
    libxtst
    libxcb
    xdpyinfo
    xprop
  ];

  installPhase =
    let
      isSelfservice = program: (builtins.match "selfservice(.*)" program) != null;
      isWfica = program: (builtins.match "wfica(.*)" program) != null;

      # These helpers read ICAROOT without accepting the generic -icaroot flag.
      isEnvOnly =
        program:
        builtins.elem program [
          "util/logmgr"
          "util/nfcui"
          "util/sendfeedback"
          "util/setlog"
          "util/storebrowse"
        ];

      icaFlag =
        program:
        if isSelfservice program then
          "--icaroot"
        else if isWfica program || isEnvOnly program then
          null
        else
          "-icaroot";

      ldLibraryPath =
        program:
        lib.concatStringsSep ":" (
          lib.optional (isWfica program) "$ICAInstDir"
          ++ [
            "$ICAInstDir/lib"
            "${lib.getLib webkitgtk_4_1}/lib/webkit2gtk-4.1/injected-bundle"
            # HdxRtcEngine loads libpulse.so.0 with dlopen, so autoPatchelf
            # cannot discover it from ELF dependencies.
            "${lib.getLib libpulseaudio}/lib"
          ]
        );

      runtimeSetup = ''
        export NIX_REDIRECTS="/usr/share/zoneinfo=${tzdata}/share/zoneinfo:/etc/zoneinfo=${tzdata}/share/zoneinfo:/etc/timezone=$ICAROOT/timezone"

        # Citrix invokes the FHS helper path; NixOS supplies the privileged wrapper here.
        if [ -x /run/wrappers/bin/fusermount3 ]; then
          NIX_REDIRECTS="$NIX_REDIRECTS:/usr/bin/fusermount3=/run/wrappers/bin/fusermount3"
        fi
      '';

      # Only the ICA engine needs the top-level client directory on the library
      # path. Leaving it enabled for UI helpers exposes Citrix's session-only
      # libproxy.so to the embedded web stack, which then fails to resolve CGP
      # symbols.
      wrapperArgs =
        program:
        lib.concatStringsSep " \\\n          " (
          lib.optional (icaFlag program != null) ''--add-flags "${icaFlag program} $ICAInstDir"''
          ++ [
            ''--set ICAROOT "$ICAInstDir"''
            ''--prefix GIO_EXTRA_MODULES : "${glib-networking}/lib/gio/modules"''
            ''--prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "$ICAInstDir/gst-plugins:${gstPluginPath}"''
            ''--prefix LD_LIBRARY_PATH : "${ldLibraryPath program}"''
            ''--set LD_PRELOAD "${libredirect}/lib/libredirect.so ${lib.getLib pcsclite}/lib/libpcsclite.so"''
            "--run ${lib.escapeShellArg runtimeSetup}"
          ]
          ++ lib.optionals (isWfica program) [
            # wfica is an X11 client (it runs under XWayland). On a Wayland
            # session Mesa's EGL loader otherwise auto-selects the Wayland
            # platform for wfica's startup OpenGL probe and segfaults in
            # wl_proxy_create_wrapper; pin the client to X11 (user-overridable).
            # See https://github.com/NixOS/nixpkgs/issues/540102
            "--set-default GDK_BACKEND x11"
            "--set-default EGL_PLATFORM x11"
          ]
          ++ lib.optionals (program == "PrimaryAuthManager") [
            # The web login dialog calls gdk_x11_window_get_xid and segfaults
            # on GDK's Wayland backend.
            # See https://github.com/NixOS/nixpkgs/issues/610528
            "--set-default GDK_BACKEND x11"
          ]
        );

      wrap = program: ''
        wrapProgramShell $out/opt/citrix-icaclient/${program} \
          ${wrapperArgs program}
      '';

      wrapLink = program: ''
        ${wrap program}
        ln -sf $out/opt/citrix-icaclient/${program} $out/bin/${baseNameOf program}
      '';

      makeBinWrapper = program: wrapperName: ''
        makeShellWrapper $out/opt/citrix-icaclient/${program} $out/bin/${wrapperName} \
          ${wrapperArgs program}
      '';

      copyCert = path: ''
        cp -v ${path} $out/opt/citrix-icaclient/keystore/cacerts/${baseNameOf path}
      '';

      mkWrappers = lib.concatMapStringsSep "\n";

      toWrap = [
        "adapter"
        "selfservice"
        "util/configmgr"
        "util/conncenter"
        "util/ctx_rehash"
        "util/ctxwebhelper"
        "util/storebrowse"
      ];
    in
    ''
      runHook preInstall

      mkdir -p $out/{bin,share/applications}
      export ICAInstDir="$out/opt/citrix-icaclient"
      export HOME=$(mktemp -d)

      # Run upstream installer in the store-path.
      sed -i \
        -e 's,^ANSWER="",ANSWER="$INSTALLER_YES",g' \
        -e 's,/bin/true,true,g' \
        -e 's, -C / , -C . ,g' \
        -e 's,^[[:space:]]*install_deviceTrust "\$ICAInstDir",      :,' \
        -e 's,^[[:space:]]*install_EPA_with_prompt "\$ICAInstDir",      :,' \
        -e 's,^[[:space:]]*install_fido2Service "\$CDSourceDir" "\$ICAInstDir",  :,' \
        ./linuxx64/hinst
      source_date=$(date --utc --date=@$SOURCE_DATE_EPOCH "+%F %T")
      faketime -f "$source_date" ${stdenv.shell} linuxx64/hinst CDROM "$(pwd)"

      # The GCC 11 package line links against libsoup 3 and WebKitGTK 4.1, but
      # the tarball still contains the legacy WebKitGTK 4.0 bundle.
      rm -rf "$ICAInstDir/Webkit2gtk4.0"

      # hinst installs this user unit outside the package for non-root installs.
      mkdir -p $out/lib/systemd/user
      sed \
        -e '/^#/d' \
        -e "s,###ICAROOT###,$ICAInstDir,g" \
        -e 's,###USER###,default,' \
        linuxx64/linuxx64.cor/ctxcwalogd.service > $out/lib/systemd/user/ctxcwalogd.service

      # FHS launcher hinst generates even for non-root installs; it hardcodes
      # store paths without any of the wrapper environment.
      rm -f "$ICAInstDir/wfica.sh"
      chmod +x "$ICAInstDir/util/setlog"
      ${mkWrappers wrapLink toWrap}
      ${makeBinWrapper "wfica" "wfica"}
      ${makeBinWrapper "util/setlog" "citrix-setlog"}
      ${mkWrappers wrap [
        "PrimaryAuthManager"
        "ServiceRecord"
        "AuthManagerDaemon"
        "util/logmgr"
        "util/nfcui"
        "util/sendfeedback"
      ]}

      # As explained in https://wiki.archlinux.org/index.php/Citrix#Security_Certificates
      echo "Expanding certificates..."
      pushd "$ICAInstDir/keystore/cacerts"
      awk 'BEGIN {c=0;} /BEGIN CERT/{c++} { print > "cert." c ".pem"}' \
        < ${cacert}/etc/ssl/certs/ca-bundle.crt
      popd

      ${mkWrappers copyCert extraCerts}

      # We support only Gstreamer 1.0
      rm $ICAInstDir/util/{gst_aud_{play,read},gst_*0.10,libgstflatstm0.10.so} || true
      ln -sf $ICAInstDir/util/gst_play1.0 $ICAInstDir/util/gst_play
      ln -sf $ICAInstDir/util/gst_read1.0 $ICAInstDir/util/gst_read

      # hinst links this plugin into FHS directories; expose it through the wrapper instead.
      mkdir -p "$ICAInstDir/gst-plugins"
      ln -s "$ICAInstDir/util/libgstflatstm1.0.so" \
        "$ICAInstDir/gst-plugins/libgstflatstm.so"

      # Expose bundled OpenCV 5.0 libs under their .so.500 SONAMEs.
      for lib in core flann geometry imgcodecs imgproc; do
        ln -sf "third_party/libopencv_$lib.so.5.0.0" "$ICAInstDir/lib/libopencv_$lib.so.500"
      done

      # `hinst` disables multimedia when it cannot link into FHS plugin
      # directories. In Nix we provide the plugin path via wrappers instead.
      sed -i 's/^MultiMedia=Off$/MultiMedia=On/' "$ICAInstDir/config/module.ini"
      grep -Fxq 'MultiMedia=On' "$ICAInstDir/config/module.ini"

      echo "We arbitrarily set the timezone to UTC. No known consequences at this point."
      echo UTC > "$ICAInstDir/timezone"

      echo "Patch .desktop files."
      for desktop in "$ICAInstDir"/desktop/*.desktop; do
        sed -i \
          -e "s#/opt/Citrix/ICAClient#$ICAInstDir#g" \
          "$desktop"

        case "$(basename "$desktop")" in
          citrixapp.desktop)
            sed -i \
              -e "s#^TryExec=.*#TryExec=$out/bin/selfservice#" \
              -e "s#^Exec=.*#Exec=$out/bin/selfservice %u#" \
              "$desktop"
            ;;
          citrixweb.desktop | ctxaadsso.desktop | fido2_llt.desktop | receiver.desktop | receiver_fido2.desktop)
            sed -i \
              -e "s#^TryExec=.*#TryExec=$out/bin/ctxwebhelper#" \
              -e "s#^Exec=.*#Exec=$out/bin/ctxwebhelper %u#" \
              "$desktop"
            ;;
          selfservice.desktop)
            sed -i \
              -e "s#^TryExec=.*#TryExec=$out/bin/selfservice#" \
              -e "s#^Exec=.*#Exec=$out/bin/selfservice#" \
              "$desktop"
            ;;
          wfica.desktop)
            sed -i \
              -e "s#^TryExec=.*#TryExec=$out/bin/adapter#" \
              -e "s#^Exec=.*#Exec=$out/bin/adapter %f#" \
              "$desktop"
            ;;
        esac
      done

      echo "Copy .desktop files."
      cp $out/opt/citrix-icaclient/desktop/*.desktop $out/share/applications/

      install -Dm444 "$ICAInstDir/desktop/Citrix-mime_types.xml" \
        $out/share/mime/packages/Citrix-mime_types.xml
      install -Dm444 "$ICAInstDir/icons/000_Receiver_64.png" \
        $out/share/icons/hicolor/64x64/apps/Citrix-Receiver.png

      # Keep the manually downloaded tarball available for rebuilds after garbage collection.
      echo "$src" > "$out/share/workspace_dependencies.pin"

      runHook postInstall
    '';

  # Make sure that `autoPatchelfHook` is executed before
  # running `ctx_rehash`.
  dontAutoPatchelf = true;
  postFixup = ''
    addAutoPatchelfSearchPath "$out/opt/citrix-icaclient/lib"
    autoPatchelf -- "$out"

    $out/opt/citrix-icaclient/util/ctx_rehash
  '';

  meta = {
    license = lib.licenses.unfree;
    description = "Citrix Workspace";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [
      khaneliman
      flacks
    ];
    homepage = "https://www.citrix.com/downloads/workspace-app/linux/workspace-app-for-linux-2611.html";
  };
})
