# fixtures/package/Dockerfile
# The image of a fake build for the test of the package workflow. The workflow
# runs "make -C ./gpdb_src/gpAux <target>" in the directory of the user.
ARG BASE
FROM ${BASE}
ARG OS
RUN if [ "$OS" = ubuntu ]; then \
      apt-get update -q && apt-get install -y -q --no-install-recommends make \
      && rm -rf /var/lib/apt/lists/*; \
    else \
      dnf -y -q install make rpm-build && dnf clean all; \
    fi
# The workflow unsets this variable. The test examines it.
ENV CONFIGURE_FLAGS=--set-in-the-image
WORKDIR /home/gpadmin
COPY Makefile /home/gpadmin/gpdb_src/gpAux/Makefile
