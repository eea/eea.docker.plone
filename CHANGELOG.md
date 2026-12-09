# Changelog

See [Github releases](https://github.com/eea/eea.docker.plone/releases)

## 2026-12-09

### Fixed
- Use HTTPS for the `archive.debian.org` bullseye apt sources in the Dockerfile.
- Pin the mr.developer sources with `rev=` instead of the unsupported `tag=`
  (`pas.plugins.eea` 1.7, `plone.app.themingplugins` 1.2). The ignored `tag=`
  made buildout check out `master`, and the build broke when
  `plone.app.themingplugins` `master` gained a `pyproject.toml` that
  setuptools 65 / Python 3.8 cannot parse.
