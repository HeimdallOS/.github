#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
set -euo pipefail
bin_dir="${1:?provide the tools directory}"
[[ "$(uname -m)" == x86_64 ]] || { echo 'image-evidence requires an amd64 runner' >&2; exit 1; }
mkdir -p "${bin_dir}"
work_dir="$(mktemp -d)"
trap 'rm -rf "${work_dir}"' EXIT
fetch() {
  curl --connect-timeout 15 --max-time 180 --retry 3 -fsSL "$1" -o "${work_dir}/$3"
  echo "$2  ${work_dir}/$3" | sha256sum -c -
}
fetch https://github.com/anchore/syft/releases/download/v1.57.2/syft_1.57.2_linux_amd64.tar.gz \
  ad92bd3ec1b94a3df01d4d0aec199afa9c42b72e86da436ff5f837914d32706b syft.tar.gz
tar -xzf "${work_dir}/syft.tar.gz" -C "${bin_dir}" syft
fetch https://github.com/google/go-containerregistry/releases/download/v0.22.1/go-containerregistry_Linux_x86_64.tar.gz \
  0ab7a1d6932a213aed964ce97666c3077fe691c8606413674a8b3e0b9ec4cda0 crane.tar.gz
tar -xzf "${work_dir}/crane.tar.gz" -C "${bin_dir}" crane
fetch https://github.com/sigstore/cosign/releases/download/v3.1.6/cosign-linux-amd64 \
  318a99ade4156a0c4113aa983b46c0a0830fa7896a096c63121ee47b610a94c6 cosign
install -m 0755 "${work_dir}/cosign" "${bin_dir}/cosign"
