#!/usr/bin/env bash
# Builds the whole website: the logo files, the edge program, and the published pages with their
# catalogue. The pages carry the program to the search dialog, so it is built before them. The result is _site/ and .build/, which wrangler.jsonc deploys together.
#
#   SITE_URL=https://example.org/ SITE_VERIFICATION=token ./build.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

pudu install
pudu run Lockup.pudu
./edge/build.sh
pudu run Publish.pudu
