# Gotchas

## mr.developer ignores `tag=` in `[sources]`

mr.developer's git backend reads only `rev=` (or `revision=`) and `branch=`.
An entry such as

    plone.app.themingplugins = git https://github.com/plone/plone.app.themingplugins tag=1.1

is accepted without any warning, but the option is ignored and the checkout
follows `master`. Use `rev=` for tags and commits:

    plone.app.themingplugins = git https://github.com/plone/plone.app.themingplugins rev=1.2

Keep the `rev=` in line with the pin in `src/plone/versions.cfg`. An unpinned
`master` can stop working with the image's Python 3.8 / setuptools 65 without
warning. This happened in 2026-12, when `plone.app.themingplugins` moved to a
`pyproject.toml` with an SPDX `license` string.

## Debian bullseye apt sources

The `plone:5.2.13` base image is Debian bullseye, which has moved to
`archive.debian.org`. The Dockerfile rewrites `sources.list` to
`https://archive.debian.org` and drops the `bullseye-updates` and
`debian-security` entries. apt 2.2 and `ca-certificates` are already in the
image, so HTTPS needs no extra packages.
