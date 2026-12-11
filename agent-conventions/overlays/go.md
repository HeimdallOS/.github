<!-- SPDX-License-Identifier: Apache-2.0 -->
## Go

- Build and test through the `Makefile` targets where there are any. In `heimdall`, `go build ./...` alone misses generated files.
- Do not bump the Go version or dependencies as a side effect of an unrelated change.
- Run the linter version the repository pins, not the one on your PATH.
- Run tests with the race detector before opening a pull request.
