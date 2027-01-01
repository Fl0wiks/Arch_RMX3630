#!/usr/bin/env bash
# Run a command on the RMX3630 over SSH using SSH_ASKPASS (no TTY needed).
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
cat > "$ap" <<'EOF'
#!/bin/sh
echo rmx3630
EOF
chmod 700 "$ap"
export SSH_ASKPASS="$ap"
export SSH_ASKPASS_REQUIRE=force
export DISPLAY=:0
exec ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password \
    -o PubkeyAuthentication=no root@172.16.42.1 "$@"
