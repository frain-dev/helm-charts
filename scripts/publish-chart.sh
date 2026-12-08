#!/usr/bin/env bash
set -euo pipefail

fail() { echo "publish-chart: $*" >&2; exit 1; }

repo="${GITHUB_REPOSITORY:?}"
tag="${CHART_SOURCE_TAG:?}"
mode="${VERIFY_ONLY:-false}"
[[ "$mode" == true || "$mode" == false ]] || fail "invalid verification mode"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "expected a vMAJOR.MINOR.PATCH chart tag"
version="${tag#v}"
release="convoy-$version"
filename="$release.tgz"
commit="$(git rev-parse --verify "refs/tags/$tag^{commit}")"
git merge-base --is-ancestor "$commit" refs/remotes/origin/main ||
  fail "$tag does not point to source on main"
git show "$commit:Chart.yaml" | grep -Fx "version: \"$version\"" >/dev/null ||
  fail "the chart version does not match $tag"

d="$(mktemp -d)"
trap 'rm -rf "$d"' EXIT
mkdir "$d/packages"
package="$d/packages/$filename"
asset_url="https://github.com/$repo/releases/download/$release/$filename"

# Discover the actual publishing URL and refuse to write to a different
# Pages source if the repository configuration has changed.
gh api "repos/$repo/pages" > "$d/pages.json"
jq -e '.build_type == "legacy" and .source.branch == "gh-pages" and .source.path == "/"' "$d/pages.json" >/dev/null ||
  fail "expected branch-based GitHub Pages from the root of gh-pages"
pages_url="$(jq -er .html_url "$d/pages.json")"
base_url="https://github.com/$repo.git"

# On a recovery run, reuse the public asset; repackaging changes its digest.
# Do not replace an existing tag, draft, or published archive.
remote_release_ref() {
  git ls-remote "$base_url" "refs/tags/$release" "refs/tags/$release^{}"
}
release_commit() {
  awk '$2 ~ /\^\{\}$/ { peeled=$1; next } { raw=$1 } END { print (peeled ? peeled : raw) }'
}
remote_tag="$(remote_release_ref)"
if gh release view "$release" --repo "$repo" --json isDraft > "$d/release.json"; then
  [[ "$(jq -r .isDraft "$d/release.json")" == false ]] || fail "$release exists as a draft"
  [[ "$(release_commit <<< "$remote_tag")" == "$commit" ]] ||
    fail "existing release tag points to different source"
  curl -fsSL --retry 3 "$asset_url" -o "$package"
else
  [[ "$mode" == false && -z "$remote_tag" ]] || fail "no reusable public release; refusing to create or replace it"
  mkdir "$d/source"
  git archive "$commit" | tar -xf - -C "$d/source"
  helm dependency build "$d/source"
  helm lint "$d/source"
  helm package "$d/source" --destination "$d/packages"
  [[ -f "$package" ]] || fail "chart package did not have the expected name"
  gh release create "$release" "$package" --repo "$repo" --target "$commit" \
    --title "$release" --notes "Helm chart $version."
  [[ "$(remote_release_ref | release_commit)" == "$commit" ]] ||
    fail "new release tag did not resolve to the expected commit"
  curl -fsSL --retry 3 "$asset_url" -o "$d/uploaded.tgz"
  cmp "$package" "$d/uploaded.tgz" || fail "uploaded archive does not match the package"
fi

chart_version="$(helm show chart "$package" | awk '/^version: / {gsub(/"/, "", $2); print $2}')"
[[ "$chart_version" == "$version" ]] || fail "the published archive has an unexpected chart version"
digest="$(shasum -a 256 "$package" | awk '{print $1}')"
index_commit="$(gh api "repos/$repo/git/ref/heads/gh-pages" --jq .object.sha)"
gh api "repos/$repo/contents/index.yaml?ref=$index_commit" > "$d/index.json"
jq -er .content "$d/index.json" | base64 -d > "$d/current.yaml"
if ruby scripts/check-chart-index.rb entry "$d/current.yaml" "$version" "$digest" "$asset_url"; then
  echo "Index already contains the verified chart"
else
  [[ "$mode" == false ]] || fail "the verified chart is not in the Pages branch index"
  helm repo index "$d/packages" --merge "$d/current.yaml" --url "${asset_url%/*}"
  ruby scripts/check-chart-index.rb addition "$d/packages/index.yaml" "$version" "$digest" "$asset_url" "$d/current.yaml"
  index_commit="$(jq -n --arg sha "$(jq -er .sha "$d/index.json")" \
    --rawfile index "$d/packages/index.yaml" --arg version "$version" \
    '{message:("Publish Helm chart " + $version), content:($index|@base64), sha:$sha, branch:"gh-pages"}' |
    gh api -X PUT "repos/$repo/contents/index.yaml" --input - --jq .commit.sha)"
fi

if [[ "$mode" == false ]]; then
  # GITHUB_TOKEN pushes do not implicitly trigger a branch-based Pages build.
  gh api -X POST "repos/$repo/pages/builds" --jq '.status'
fi

attempts=1
[[ "$mode" == true ]] || attempts=30
for ((i=1; i<=attempts; i++)); do
  if built_commit="$(gh api "repos/$repo/pages/builds/latest" --jq 'select(.status == "built") | .commit')" &&
     [[ "$built_commit" == "$index_commit" ]] &&
     curl -fsSL "${pages_url%/}/index.yaml" -o "$d/public.yaml" &&
     ruby scripts/check-chart-index.rb entry "$d/public.yaml" "$version" "$digest" "$asset_url" >/dev/null 2>&1; then
    mkdir "$d/pulled"
    helm pull convoy --repo "$pages_url" --version "$version" --destination "$d/pulled"
    cmp "$package" "$d/pulled/$filename" || fail "the public Helm pull did not match the release archive"
    echo "Verified Pages build $built_commit and public $filename ($digest)"
    exit 0
  fi
  (( i == attempts )) || sleep 15
done
fail "Pages has not built index commit $index_commit and exposed the verified chart"
