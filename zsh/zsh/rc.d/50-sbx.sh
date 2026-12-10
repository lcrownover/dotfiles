sbxname() { echo "claude-$(basename "$PWD")"; }

sbx-allow-network() {
    if [ -z "$1" ]; then
        echo "usage: sbx-allow-network DOMAIN"
    fi
    sbx policy allow network "\*$1"
}
