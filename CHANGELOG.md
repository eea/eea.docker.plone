# Changelog

See [Github releases](https://github.com/eea/eea.docker.plone/releases)

## 2026-12-18

### Changed
- Jenkins builds, tests and pushes `eeacms/plone` (`latest` on master, the git
  tag on tags); the Docker Hub automated build is disabled.

### Fixed
- TEMPORARY: the Plone 5.2.13 and Zope 4.8.7 buildout versions files are kept in
  `src/plone/` (`plone-5.2.13-versions.cfg`, `zope-4.8.7-versions*.cfg`) and
  `buildout-base.cfg` points at them, because the proxy used by the Jenkins agents
  blocks `zopefoundation.github.io`. Revert once that host is allowed again.

## 2026-12-09

### Fixed
- Use HTTPS for the `archive.debian.org` bullseye apt sources in the Dockerfile.
- Pin the mr.developer sources with `rev=` instead of the unsupported `tag=`
  (`pas.plugins.eea` 1.7, `plone.app.themingplugins` 1.2). The ignored `tag=`
  made buildout check out `master`, and the build broke when
  `plone.app.themingplugins` `master` gained a `pyproject.toml` that
  setuptools 65 / Python 3.8 cannot parse.
