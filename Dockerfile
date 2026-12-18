FROM plone:5.2.13
LABEL maintainer="EEA: IDM2 A-Team <eea-edw-a-team-alerts@googlegroups.com>"

ENV GRAYLOG=logcentral.eea.europa.eu:12201 \
    GRAYLOG_FACILITY=eea.docker.plone

RUN mv /docker-entrypoint.sh /plone-entrypoint.sh \
 && mv /docker-initialize.py /plone_initialize.py \
 && mv /plone/instance/buildout.cfg /plone/instance/plone-buildout.cfg \
 && mv /plone/instance/develop.cfg /plone/instance/plone-develop.cfg \
 #Update bullseye repositories
 && sed -i 's|https\?://deb.debian.org|https://archive.debian.org|g' /etc/apt/sources.list \
 && sed -i '/debian-security/d' /etc/apt/sources.list \
 && sed -i '/bullseye-updates/d' /etc/apt/sources.list \
 # TEMPORARY: use the local copies of the Plone/Zope versions files, because the EEA proxy
 # blocks zopefoundation.github.io. Revert (drop this sed and src/plone/plone-5.2.13-versions.cfg,
 # src/plone/zope-4.8.7-versions*.cfg) once that host is allowed again.
 && sed -i 's|https://dist.plone.org/release/5.2.13/versions.cfg|plone-5.2.13-versions.cfg|' /plone/instance/buildout-base.cfg \
 && grep -q '^    plone-5.2.13-versions.cfg$' /plone/instance/buildout-base.cfg

COPY src/docker/* /
COPY src/plone/* /plone/instance/
RUN /docker-setup.sh
