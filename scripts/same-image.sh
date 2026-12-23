#!/usr/bin/env bash
# Compares two local images by upstream image, settings and Debian packages.
# Image digests can't tell, because every build writes new file times.
#
# Usage: same-image.sh <published image> <new image>
# Exit code: 0 the same, 1 different (and prints how), 2 could not compare.
set -uo pipefail

# Chained with &&, so a failure in any step counts. dpkg-query fills in the
# ${...} fields, not the shell.
# shellcheck disable=SC2016
describe() {
  echo '# Settings' &&
    docker image inspect --format '{{json .Config}}' "$1" | jq -eS . &&
    echo '# Upstream layers' &&
    # The last layer is our package upgrade, which differs in every build.
    docker image inspect --format '{{json .RootFS.Layers}}' "$1" |
    jq -er '.[:-1][]' &&
    echo '# Packages' &&
    docker run --rm --network none --entrypoint dpkg-query "$1" \
      -W -f '${Package} ${Architecture} ${Version}\n'
}

work="$(mktemp -d)" || exit 2
trap 'rm -rf "$work"' EXIT
describe "$1" > "$work/published" || exit 2
describe "$2" > "$work/new" || exit 2
diff -U0 "$work/published" "$work/new"
