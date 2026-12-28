#!/bin/sh
# Fills /apex. Android's init runs this as its apexd-bootstrap service, see
# apex_jasmine_sprout.rc.
#
# LineageOS 18.1 keeps its APEX packages as plain folders in /system/apex. Android's
# init normally shows them under /apex, but Sailfish's build leaves that step out
# because Sailfish handles the mounts. Without them no Android program can start:
# even the linker is in there. This does what init's mount_namespace.cpp does.
#
# It must run after init has started, because init puts a new, empty /apex on top.

PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH

if ! grep -q ' /apex tmpfs ' /proc/mounts; then
    mount -t tmpfs -o mode=0755,nodev,noexec,nosuid tmpfs /apex || exit 1
fi

for package in /system/apex/*/ /system_ext/apex/*/ /product/apex/*/ /vendor/apex/*/; do
    manifest=${package}apex_manifest.pb
    [ -f "$manifest" ] || continue
    # The folder is named com.android.art.release, for example, but the package is
    # com.android.art. The manifest starts with a tag, the length and the name.
    length=$(od -An -tu1 -j1 -N1 "$manifest" | tr -d ' ')
    name=$(dd if="$manifest" bs=1 skip=2 count="$length" 2>/dev/null)
    case $name in
        ''|*[!A-Za-z0-9._]*) echo "No usable name in $manifest" >&2; continue ;;
    esac
    [ -e "/apex/$name/apex_manifest.pb" ] && continue
    mkdir -p "/apex/$name"
    mount --bind "${package%/}" "/apex/$name" || echo "Could not mount $package" >&2
done

# Android's linker reads its library locations from /linkerconfig/ld.config.txt. Init
# made that list while /apex was still empty, and the mount that puts it in place runs
# before init covers /linkerconfig with a new, empty folder. Without a complete list
# some programs can't find their libraries: vendor.qseecomd exits with status 1 and
# init then waits for it forever. So make the list again now that /apex is filled.
umask 022
if /system/bin/linkerconfig --target /linkerconfig; then
    # Sailfish's own Android programs, such as minisfservice, are in a folder that the
    # list doesn't know. Give them the same library locations as Android's programs.
    list=/linkerconfig/ld.config.txt
    line='dir.system = /usr/libexec/droid-hybris/system/bin/'
    if ! grep -qxF "$line" "$list"; then
        { echo "$line"; cat "$list"; } > "$list.new" && mv -f "$list.new" "$list"
    fi
    chmod -R a+rX /linkerconfig
else
    echo "Could not make the linker's settings" >&2
fi

# Tell systemd's log what is there
echo "APEX packages: $(ls /apex | tr '\n' ' ')"
[ -e /apex/com.android.runtime/bin/linker64 ]
