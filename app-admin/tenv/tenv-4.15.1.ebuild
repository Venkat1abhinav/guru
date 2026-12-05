# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module

DESCRIPTION="Version manager for OpenTofu, Terraform, Terragrunt, Terramate and Atmos"
HOMEPAGE="https://github.com/tofuutils/tenv"

SRC_URI="
	https://github.com/tofuutils/tenv/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/Venkat1abhinav/tenv-distfiles/releases/download/v${PV}/${P}-deps.tar.xz
"
LICENSE="Apache-2.0 BSD-2 BSD MIT MPL-2.0 Unicode-DFS-2016"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="proxy"

BDEPEND+=" >=dev-lang/go-1.26.11:="
src_compile() {
	local ldflags="-X main.version=v${PV}"
	local bin

	# Always build the main version manager.
	CGO_ENABLED=0 ego build \
		-trimpath \
		-ldflags "${ldflags}" \
		-o "${T}/tenv" \
		./cmd/tenv || die "Failed to build tenv"

	# Optionally build command proxies.
	if use proxy; then
		for bin in tofu terraform terragrunt terramate tf atmos; do
			CGO_ENABLED=0 ego build \
				-trimpath \
				-o "${T}/${bin}" \
				"./cmd/${bin}" || die "Failed to build ${bin}"
		done
	fi
}

src_install() {
	local bin

	dobin "${T}/tenv"

	if use proxy; then
		for bin in tofu terraform terragrunt terramate tf atmos; do
			dobin "${T}/${bin}"
		done
	fi
}
