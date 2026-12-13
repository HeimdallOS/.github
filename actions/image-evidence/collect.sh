#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
set -euo pipefail
image="${EVIDENCE_IMAGE:?provide a digest-pinned image}"
out="${EVIDENCE_OUTPUT:?provide an output directory}"
sign="${EVIDENCE_SIGN:-true}"
[[ "${image}" =~ ^ghcr.io/heimdallos/[a-z0-9._/-]+(:[a-zA-Z0-9._-]+)?@sha256:[0-9a-f]{64}$ ]] || {
  echo "expected a digest-pinned HeimdallOS image, got ${image}" >&2; exit 1;
}
[[ "${sign}" == true || "${sign}" == false ]] || exit 1
mkdir -p "${out}"
repository="${image%@*}"
repository="${repository%%:*}"
manifest="$(crane manifest "${image}")"
platforms="$(mktemp)"
trap 'rm -f "${platforms}"' EXIT
if jq -e '.manifests' <<< "${manifest}" > /dev/null; then
  jq -r '.manifests[] | select(.platform.os != "unknown") |
    [.digest, ([.platform.os, .platform.architecture, (.platform.variant // empty)] | join("/"))] | @tsv' \
    <<< "${manifest}" > "${platforms}"
else
  platform="$(crane config "${image}" | jq -r '[.os, .architecture, (.variant // empty)] | join("/")')"
  printf '%s\t%s\n' "${image##*@}" "${platform}" > "${platforms}"
fi
[[ -s "${platforms}" ]] || { echo "no image platforms found for ${image}" >&2; exit 1; }
issuer=https://token.actions.githubusercontent.com
if [[ "${sign}" == true ]]; then
  cosign sign --yes "${image}"
  cosign verify --certificate-identity "${EVIDENCE_IDENTITY:?}" \
    --certificate-oidc-issuer "${issuer}" "${image}" > /dev/null
fi
while IFS=$'\t' read -r digest platform; do
  [[ "${digest}" =~ ^sha256:[0-9a-f]{64}$ && "${platform}" =~ ^[a-z0-9]+/[a-z0-9]+(/[a-z0-9]+)?$ ]] || exit 1
  subject="${repository}@${digest}"
  name="${repository##*/}-${platform//\//-}-${digest#sha256:}"
  syft scan "registry:${subject}" --platform "${platform}" \
    -o "spdx-json=${out}/${name}.spdx.json" \
    -o "cyclonedx-json=${out}/${name}.cdx.json" \
    -o "syft-json=${out}/${name}.syft.json"
  printf '%s\t%s\t%s\n' "${subject}" "${platform}" "${name}" >> "${out}/platforms.tsv"
  if [[ "${sign}" == true ]]; then
    if [[ "${subject##*@}" != "${image##*@}" ]]; then
      cosign sign --yes "${subject}"
    fi
    cosign verify --certificate-identity "${EVIDENCE_IDENTITY}" \
      --certificate-oidc-issuer "${issuer}" "${subject}" > /dev/null
    for spec in spdxjson:spdx cyclonedx:cdx; do
      type="${spec%:*}"
      suffix="${spec#*:}"
      cosign attest --yes --type "${type}" --predicate "${out}/${name}.${suffix}.json" "${subject}"
      cosign verify-attestation --type "${type}" \
        --certificate-identity "${EVIDENCE_IDENTITY}" \
        --certificate-oidc-issuer "${issuer}" "${subject}" > /dev/null
    done
  fi
done < "${platforms}"
