# Publishing a chart

Merge the reviewed chart and test its default image and upgrade path before tagging.
Push a new `vMAJOR.MINOR.PATCH` tag on the reviewed commit on `main`; the tag
must match `Chart.yaml` and point to a commit containing this release workflow. The workflow uploads the chart to GitHub Releases and
updates `index.yaml` on `gh-pages`. The repository's built-in Actions token is
the only credential it uses. It explicitly requests a Pages build because that
token's index write does not trigger one automatically. Pages must retain
`gh-pages` at the repository root as its publishing source.

The workflow checks that Pages built the index commit and that the public index
and `helm pull` serve the
same archive and checksum. A release upload can succeed before Pages goes live;
don't report the chart as available until the pull check passes.

Use the **Release Charts** workflow from `main` to recover an existing source
tag. Leave `verify_only` enabled for a read-only verification of a release that
is already public. If upload succeeded and only indexing or Pages failed, turn it off to resume
using the existing public archive for the same commit. The workflow will not
overwrite an existing release tag or catalog entry. If a failed upload left
a draft or a tag without a public asset, check the draft's commit and archive
before finishing it manually, then resume the index step.
