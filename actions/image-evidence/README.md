<!-- SPDX-License-Identifier: Apache-2.0 -->
<!-- Copyright The HeimdallOS Authors. -->

# Image evidence

This composite action generates SPDX and CycloneDX JSON for every platform in a digest-pinned HeimdallOS image. It signs the index and platform manifests, attests both SBOM formats to each platform digest, and verifies the signatures and attestations against the calling workflow's exact OIDC identity before succeeding.

Use an amd64 Linux runner with jq and authenticated registry access. Grant the calling job `contents: read`, `packages: write` and `id-token: write`. Pin this action to a reviewed commit. Pass `image`, including `@sha256:...`, and an `output-directory`. Attach that directory to the release: the action does not publish a GitHub release. `platforms.tsv` maps each subject digest and platform to its SBOM filenames.

Set `sign: 'false'` for local collection without registry mutations. This mode does not produce signature evidence. The action does not claim SLSA provenance or a passing vulnerability scan.

The manual `image-evidence` workflow creates the temporary `w3-supply-chain-probe` package and tests amd64 and arm64 attestations. Delete its package versions after inspecting the saved evidence; no release or Git tag is created.

Syft JSON is retained alongside SPDX and CycloneDX so Grype can recover the OCI product digest for scoped OpenVEX matching. SPDX conversion can lose that source context. The optional `certificate-identity` input selects the exact reusable signing workflow; it never widens the issuer or uses a regular expression.
