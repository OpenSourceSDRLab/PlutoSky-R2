#!/usr/bin/env bash
# Validate an unmodified upstream v0.40 checkout before applying the R2 patch.
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: bash $0 /path/to/plutosdr-fw" >&2
    exit 2
fi

upstream=$(cd "$1" && pwd)
source_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

check_commit() {
    local directory=$1 expected=$2 actual
    actual=$(git -C "$directory" rev-parse HEAD)
    if [[ $actual != "$expected" ]]; then
        echo "Unexpected commit in $directory: $actual (expected $expected)" >&2
        exit 1
    fi
    if [[ -n $(git -C "$directory" status --porcelain) ]]; then
        echo "Checkout must be clean: $directory" >&2
        exit 1
    fi
}

check_commit "$upstream" cdf8dadba3a72dfe35ba73a76a387ce9297bd25c
check_commit "$upstream/linux" bf1d49f17fa9e15bc40be2615ef67cdf023f660a
check_commit "$upstream/u-boot" b234cb3ae435f30c7d85ab589193fc9b93c7586d
check_commit "$upstream/buildroot" 2e2994de5213abfa63ab5cf5f9291bf62b53d094
check_commit "$upstream/br2-external" 46fb2fa54870cbddd0e5a6a26548c410723b0815
check_commit "$upstream/hdl" b62abeff22d613d08e1aeb7f94850ab6a6576a74

patch --directory="$upstream" --dry-run --batch --forward --fuzz=0 -p1 \
    < "$source_dir/plutosky-r2-plutosdr-fw-v0.40.patch"
echo "PlutoSky R2 v0.40 patch matches the pinned upstream checkout."
