# syntax=docker/dockerfile:1
#
# Kimai 2.74.0 for Railway.
#
# Base: the official image kimai/kimai2:2.74.0 (Apache + PHP 8.5, pushed
# 2026-11-28), pinned by digest. To upgrade, change the tag and digest
# together and redeploy; Kimai's entrypoint runs the database migrations.
#
# Added: railway-start.sh seeds the /opt/kimai/var volume from the image's
# skeleton, validates the admin variables (never a fatal exit, never an open
# instance) and then runs the image's own /entrypoint.sh.
FROM kimai/kimai2:2.74.0@sha256:66538f228da652fb14ae5ec4046af76472200acc10c4c1825cf5cba4a3607a2b

RUN cp -a /opt/kimai/var /opt/railway-var-skeleton
COPY --chmod=0755 railway-start.sh /usr/local/bin/railway-start.sh
ENV PORT=8001
EXPOSE 8001
CMD ["/usr/local/bin/railway-start.sh"]
