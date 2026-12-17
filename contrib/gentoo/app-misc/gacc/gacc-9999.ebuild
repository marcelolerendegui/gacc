# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3

DESCRIPTION="One folder per Google account for gcloud and gwscli"
HOMEPAGE="https://github.com/marcelolerendegui/gacc"
EGIT_REPO_URI="https://github.com/marcelolerendegui/gacc.git"

LICENSE="MIT"
SLOT="0"

RDEPEND="
	app-shells/bash
	dev-lang/python
	sys-apps/util-linux
	app-admin/google-cloud-cli
	app-misc/gwscli
"

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" install
	einstalldocs
}
