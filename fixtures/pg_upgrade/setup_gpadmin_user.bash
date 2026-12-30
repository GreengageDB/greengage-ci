#!/bin/bash
# The fake of gpdb_src/concourse/scripts/setup_gpadmin_user.bash of the product.
# The workflow runs it as root. After it, the user gpadmin can write to /logs
# and to /home/gpadmin.
set -euo pipefail
id gpadmin > /dev/null 2>&1 || useradd -m -s /bin/bash gpadmin
chown -R gpadmin:gpadmin /home/gpadmin
mkdir -p /logs
chmod 777 /logs
