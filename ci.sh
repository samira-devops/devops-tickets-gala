#!/bin/sh
# The checks your CI runs. The workflow runs this same file.
#   sh ci.sh          everything
#   sh ci.sh fast     no image
#   sh ci.sh image    only the image
set -eu
cd "$(dirname "$0")"
checks=${1:-all}

if [ "$checks" != image ]; then
  # first: install v2's packages. A clean GitHub runner has none, and the API checks need them.
  # then: one line for every kind of check you chose, for example:
  # node --test v2/test/pricing.test.js
  # node --test v2/test/api.test.js
  npm ci --prefix v2
  node --test v2/test/api.test.js
fi

if [ "$checks" != fast ]; then
  sh ci/smoke.sh v2
fi
