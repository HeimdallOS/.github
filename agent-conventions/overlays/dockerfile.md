<!-- SPDX-License-Identifier: Apache-2.0 -->
## Dockerfiles

- Pin versions with a build argument, not inline.
- Do not download upstream tarballs with `curl` or `wget` in a build step without a checksum.
- Images run as a non-root user unless they need privileges, and the pull request says why.
