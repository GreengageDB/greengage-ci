# A fake of gpAux/Makefile of the product. The targets are the same as in the real
# file, but they make small packages. The packages are real, so that the
# installation test of the workflow can install them.
NAME := greengage0
VERSION := 0.00.00
ARTIFACTS_DIR := $(CURDIR)/../Package
# The major version of the OS: the "el" part of the name of an rpm package
EL := $(shell . /etc/os-release && echo $${VERSION_ID%%.*})

# The environment that the workflow gives to the build. The test examines it.
define build-info
	@mkdir -p $(ARTIFACTS_DIR)
	@printf 'TARGET=%s\nBUILDNUMBER=%s\nSKIP_UNITTESTS=%s\nCONFIGURE_FLAGS=%s\n' \
		$(1) "$$BUILDNUMBER" "$$SKIP_UNITTESTS" "$$CONFIGURE_FLAGS" > $(ARTIFACTS_DIR)/build-info.txt
endef

pkg-deb :
	$(call build-info,pkg-deb)
	@rm -rf deb-root && mkdir -p deb-root/DEBIAN deb-root/usr/bin
	@printf '#!/bin/sh\necho ok\n' > deb-root/usr/bin/$(NAME)
	@chmod 755 deb-root/usr/bin/$(NAME)
	@printf 'Package: $(NAME)\nVersion: $(VERSION)\nArchitecture: amd64\nMaintainer: CI <ci@example.com>\nDescription: CI test package\n Temporary package of the test.\n' > deb-root/DEBIAN/control
	@dpkg-deb --root-owner-group --build deb-root $(ARTIFACTS_DIR)/$(NAME)_$(VERSION)_amd64.deb > /dev/null
	@cp $(ARTIFACTS_DIR)/$(NAME)_$(VERSION)_amd64.deb $(ARTIFACTS_DIR)/$(NAME)-dbgsym_$(VERSION)_amd64.ddeb
	@for ext in build buildinfo changes; do echo "fake $$ext" > $(ARTIFACTS_DIR)/$(NAME)_$(VERSION)_amd64.$$ext; done

pkg-rpm :
	$(call build-info,pkg-rpm)
	@rm -rf rpmbuild && mkdir -p rpmbuild
	@printf '%s\n' 'Name: $(NAME)' 'Version: $(VERSION)' 'Release: 1.el$(EL)' \
		'Summary: CI test package' 'License: Apache-2.0' \
		'%description' 'Temporary package of the test.' \
		'%install' 'mkdir -p %{buildroot}/usr/bin' \
		"printf '#!/bin/sh\necho ok\n' > %{buildroot}/usr/bin/$(NAME)" \
		'%files' '%attr(755,root,root) /usr/bin/$(NAME)' > rpmbuild/test.spec
	@rpmbuild -bb --define "_topdir $(CURDIR)/rpmbuild" --define "_rpmdir $(ARTIFACTS_DIR)" \
		--define "_build_name_fmt %{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}.rpm" \
		rpmbuild/test.spec > /dev/null

.PHONY : pkg-deb pkg-rpm
