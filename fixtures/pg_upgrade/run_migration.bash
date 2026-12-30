#!/bin/bash
# The fake of the test of the product. It writes what the workflow gave to it to
# /logs/result.txt, and the test examines the file.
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
