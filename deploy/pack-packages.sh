#!/bin/sh
# usage: deploy/pack-packages.sh [OUT]   Run from the repository root. Builds Vials'
# programs and pages and packs them into OUT (default pk-up.tar) with what its hourly job needs,
# catalog included: the install on the server rebuilds the pages with it.
set -eu
out=${1:-pk-up.tar}; dir=$(mktemp -d); trap 'rm -rf "$dir"' EXIT
mkdir "$dir/up"
for p in vials refresh; do (cd "apps/$p" && blood build "$p.main" -o "$dir/up/$p"); done
blood build refresh.build.main -o "$dir/up/catalog"
"$dir/up/catalog" packages "$dir/dist"
strip "$dir"/up/vials "$dir"/up/refresh "$dir"/up/catalog
cp deploy/blood-packages*.* "$dir/up/"
tar -C "$dir/dist" --zstd -cf "$dir/up/dist.tar.zst" .
# The job builds the site away from the repository, so the files both sites use go along in shared/,
# from the blood-docs commit the submodule pins.
mkdir -p "$dir/site/shared/gen/std" "$dir/site/shared/assets" "$dir/site/shared/examples" "$dir/site/repo"
(cd packages && cp -r assets content data gen home.html "$dir/site/")
(cd blood-docs && cp -r assets/fonts assets/site.css assets/reference.js assets/blood.svg assets/favicon.svg assets/hemo-mark.png assets/hemo.js assets/hemo.wasm assets/keys.js assets/source.js "$dir/site/shared/assets/")
cp blood-docs/gen/std/index.json "$dir/site/shared/gen/std/"
cp -r blood-docs/gen/pkg "$dir/site/shared/gen/"
# The files View source shows. catalog writes their copies into the pages on every rebuild.
git ls-files apps pkg packages/home.html packages/assets packages/content | tar c -T - | tar x -C "$dir/site/repo"
(cd blood-docs && git ls-files pkg/chrome pkg/listing | tar c -T - | tar x -C "$dir/site/repo" --transform 's,^,blood-docs/,')
cp -r blood-docs/examples/api "$dir/site/shared/examples/"
tar -C "$dir/site" --zstd -cf "$dir/up/site.tar.zst" .
tar -C "$dir/up" -cf "$out" .
ls -l "$out"
