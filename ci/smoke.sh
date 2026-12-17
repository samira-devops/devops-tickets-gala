#!/bin/sh
# The image check: build the image, run it, wait until it opens, buy, check the answer.
#   sh ci/smoke.sh v2
# It prints one "checking:" line per check, and at the end "smoke: PASS",
# or "smoke: FAIL" when the check on the line above it failed.
set -eu
dir=${1:-v2}
tag="tickets:smoke-$$"
name="smoke-$$"
port=3999

finish() {
  rc=$?
  docker rm -f "$name" >/dev/null 2>&1 || true
  docker rmi "$tag" >/dev/null 2>&1 || true
  if [ "$rc" -eq 0 ]; then echo "smoke: PASS"; else echo "smoke: FAIL (the check above)"; fi
  exit "$rc"
}
trap finish EXIT

echo "checking: the image builds"
docker build -q -t "$tag" -f Dockerfile "$dir" >/dev/null
# add what your image needs to run, if it is not in the Dockerfile
docker run -d --name "$name" -p "$port:3000" -e STORE=sqlite -e OFFICE_ID="${OFFICE_ID:-T-0000}" "$tag" >/dev/null
echo "checking: the app opens (it takes a few seconds)"
curl -fs --retry 15 --retry-delay 1 --retry-all-errors "http://localhost:$port/ready" >/dev/null

echo "checking: a purchase answers with a ticket number"
curl -fsS "http://localhost:$port/buy?name=smoke" | grep -q '"ticket":'

# your checks: each line buys a ticket and checks the answer. Where a line has ___ , write in its place the value
# the rule promises (a number). A line whose ___ is still there fails.
echo "checking: R2, the price of a vip ticket"
curl -fsS "http://localhost:$port/buy?name=smoke&kind=vip" | grep -q '"price":250'
echo "checking: R4, a code that isn't the concert's takes nothing off"
curl -fsS "http://localhost:$port/buy?name=smoke&kind=vip&promo=NOT-A-CODE" | grep -q '"price":250'
