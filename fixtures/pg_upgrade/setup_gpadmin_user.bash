#!/bin/bash
# The fake of gpdb_src/concourse/scripts/setup_gpadmin_user.bash of the product.
# The workflow runs it as root. After it, the user gpadmin can write to /logs.
set -euo pipefail
id gpadmin > /dev/null 2>&1 || useradd -m -s /bin/bash gpadmin
mkdir -p /logs
chmod 777 /logs
