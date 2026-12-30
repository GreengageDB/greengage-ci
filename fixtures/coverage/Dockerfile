FROM ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip && \
    rm -rf /var/lib/apt/lists/*

RUN pip3 install --break-system-packages coverage

RUN mkdir -p /home/gpadmin/gpdb_src/concourse/scripts \
             /home/gpadmin/gpdb_src/gpMgmt/test

COPY common.bash /home/gpadmin/gpdb_src/concourse/scripts/common.bash
COPY coveragerc /home/gpadmin/gpdb_src/gpMgmt/test/coveragerc_combine_report
COPY mycode.py  /home/gpadmin/gpdb_src/mycode.py

WORKDIR /home/gpadmin
