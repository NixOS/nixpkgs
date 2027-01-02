#! @runtimeShell@
# shellcheck shell=bash

set -e

export PATH=@path@:$PATH

# Re-exec ourselves in a private mount namespace so that our bind
# mounts get cleaned up automatically.
if [ -z "$NIXOS_ENTER_REEXEC" ]; then
    export NIXOS_ENTER_REEXEC=1
    if [ "$(id -u)" != 0 ]; then
        extraFlags="-r"
    fi
    exec unshare --fork --mount --uts --mount-proc $extraFlags -- "$0" "$@"
else
    mount --make-rprivate /
fi

mountPoint=/mnt
system=/nix/var/nix/profiles/system
command=("$system/sw/bin/bash" "--login")
silent=0

while [ "$#" -gt 0 ]; do
    i="$1"; shift 1
    case "$i" in
        --root)
            mountPoint="$1"; shift 1
            ;;
        --system)
            system="$1"; shift 1
            ;;
        --help)
            exec man nixos-enter
            exit 1
            ;;
        --command|-c)
            command=("$system/sw/bin/bash" "-c" "$1")
            shift 1
            ;;
        --silent)
            silent=1
            ;;
        --)
            command=("$@")
            break
            ;;
        *)
            echo "$0: unknown option \`$i'"
            exit 1
            ;;
    esac
done

if [[ ! -e $mountPoint/etc/NIXOS ]]; then
    echo "$0: '$mountPoint' is not a NixOS installation" >&2
    exit 126
fi

mkdir -p "$mountPoint/dev" "$mountPoint/sys" "$mountPoint/proc"
chmod 0755 "$mountPoint/dev" "$mountPoint/sys" "$mountPoint/proc"
mount --rbind /dev "$mountPoint/dev"
mount --rbind /sys "$mountPoint/sys"
mount --rbind /proc "$mountPoint/proc"

# modified from https://github.com/archlinux/arch-install-scripts/blob/bb04ab435a5a89cd5e5ee821783477bc80db797f/arch-chroot.in#L26-L52
chroot_add_resolv_conf() {
    local chrootDir="$1" resolvConf="$1/etc/resolv.conf"

    [[ -e /etc/resolv.conf ]] || return 0

    # Handle resolv.conf as a symlink to somewhere else.
    if [[ -L "$resolvConf" ]]; then
      # readlink(1) should always give us *something* since we know at this point
      # it's a symlink. For simplicity, ignore the case of nested symlinks.
      # We also ignore the possibility of `../`s escaping the root.
      resolvConf="$(readlink "$resolvConf")"
      if [[ "$resolvConf" = /* ]]; then
        resolvConf="$chrootDir$resolvConf"
      else
        resolvConf="$chrootDir/etc/$resolvConf"
      fi
    fi

    # ensure file exists to bind mount over
    if [[ ! -f "$resolvConf" ]]; then
      install -Dm644 /dev/null "$resolvConf" || return 1
    fi

    mount --bind /etc/resolv.conf "$resolvConf"
}

chroot_add_resolv_conf "$mountPoint" || echo "$0: failed to set up resolv.conf" >&2

chroot_has_users() {
    chroot "$mountPoint" "$system/sw/bin/bash" -c '[[ -s /etc/passwd ]]'
}

# The users are bind-mounted in our private mount namespace, so that only
# passwords end up in the target system. The empty files that are used as mount
# points stay behind, other sessions might have mounted over them as well.
chroot_add_temporary_users() {
    # shellcheck disable=SC2016
    chroot "$mountPoint" "$system/sw/bin/bash" -c '
        set -e
        PATH=$1/sw/bin
        umask 0022
        install -m 0700 -d /root

        passwordFiles=$(dirname "$(readlink -m /etc/passwd)")
        mkdir -p "$passwordFiles"
        cd "$passwordFiles"
        touch passwd group
        [[ -e shadow ]] || install -m 0000 /dev/null shadow

        temporaryUsers=$(mktemp -d -p /run)
        if [[ -e $1/temporary-users ]]; then
            cp "$1/temporary-users/"{passwd,group} "$temporaryUsers"
        else
            echo "root:x:0:0:System administrator:/root:/run/current-system/sw/bin/bash" > "$temporaryUsers/passwd"
            echo "root:x:0:" > "$temporaryUsers/group"
        fi
        chmod 0644 "$temporaryUsers/"{passwd,group}
        mount --bind "$temporaryUsers/passwd" passwd
        mount --bind "$temporaryUsers/group" group
        rm -r "$temporaryUsers"
    ' bash "$system"
}

(
    # If silent, write both stdout and stderr of activation script to /dev/null
    # otherwise, write both streams to stderr of this process
    if [ "$silent" -eq 1 ]; then
        exec 2>/dev/null
    fi

    # Run the activation script. Set $LOCALE_ARCHIVE to suppress some Perl locale warnings.
    LOCALE_ARCHIVE="$system/sw/lib/locale/locale-archive" IN_NIXOS_ENTER=1 chroot "$mountPoint" "$system/activate" 1>&2 || true

    # Only create what is needed inside the chroot, the rest is created on boot.
    # Hide the unhelpful "failed to replace specifiers" errors caused by missing /etc/machine-id.
    chroot "$mountPoint" "$system/sw/bin/systemd-tmpfiles" --create --prefix=/root --prefix=/tmp --prefix=/var/tmp 2> /dev/null || true
)

# HOSTNAME is unset to not accidentally build a nixos configuration named like the ISO.
# NIX_REMOTE is unset to not use the ISOs nix daemon by accident.
unset HOSTNAME NIX_REMOTE TMPDIR

# Systems that create their users on boot have none before the first boot.
if ! chroot_has_users; then
    chroot_add_temporary_users || echo "$0: failed to add temporary users" >&2
fi

exec chroot "$mountPoint" "${command[@]}"
