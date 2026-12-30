#!/bin/bash
# The fake of the test of the product. It creates the log directories for
# collect-logs and writes what the workflow gave to it to /logs/result.txt.
mkdir -p \
  gpdb_src/src/bin/pg_upgrade/tmp_check/datadirs/log \
  gpdb_src/src/bin/pg_upgrade/tmp_check/datadirs/gpAdminLogs \
  ggdb6_src/gpAux/gpdemo/datadirs/gpAdminLogs \
  gpAdminLogs
{
  echo "SCRIPT=$0"
  echo "USER=$(id -un)"
  echo "SQL_SCHEMA=$SQL_SCHEMA"
  echo "SQL_SCHEMA_HAS_DATA=$([ -s "$SQL_SCHEMA" ] && echo yes || echo no)"
  echo "CLEANUP_SCRIPT=$CLEANUP_SCRIPT"
  echo "CLEANUP_EXISTS=$([ -f "$CLEANUP_SCRIPT" ] && echo yes || echo no)"
  echo "DUMP_OPTIONS=$DUMP_OPTIONS"
  echo "GGDB6_IMAGE=$GGDB6_IMAGE"
  echo "BASE=$(cat /home/gpadmin/BASE)"
} > /logs/result.txt
