#!/bin/bash

UPSTART_CONFIG_CONTENT=$(cat <<-SCRIPTEND
start on devcap_ready

script
    zram_supported=\`devcap-get-feature -a zram\`
    if [ "\$zram_supported" -ne "0" ]; then
        echo PUT_ZRAM_SIZE_HERE > /sys/block/zram0/disksize
        mkswap /dev/zram0
        swapon /dev/zram0
        sleep infinity
    fi
end script
SCRIPTEND
)

function make_zram_config() {
    LOCAL_ZRAM_CONFIG_CONTENT="$UPSTART_CONFIG_CONTENT"

    # Substitute the placeholder with the actual zram size
    ZRAM_NEW_SIZE=$1
    echo "${LOCAL_ZRAM_CONFIG_CONTENT//PUT_ZRAM_SIZE_HERE/$ZRAM_NEW_SIZE}"
}

# Main script execution
if [ -n "$1" ]; then
    mntroot rw
    make_zram_config "$1" > /etc/upstart/zram_setup.conf
    mntroot ro
fi