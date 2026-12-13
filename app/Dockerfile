# No "# syntax=" line on purpose: it would pull a Dockerfile frontend by tag at build
# time. The frontend built into the pinned BuildKit (see app.yml) is used instead.

# Base pinned by digest, written out in both FROM lines so Dependabot can bump them.

# ---------------------------------------------------------------- build
FROM python:3.13-slim-trixie@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7 AS build
ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /build
COPY requirements.txt .
RUN python -m venv /opt/venv \
 && /opt/venv/bin/pip install --require-virtualenv --require-hashes --no-deps -r requirements.txt \
 && /opt/venv/bin/pip uninstall -y pip
COPY service/ /opt/app/service/
# Precompile now: at runtime the filesystem is read-only.
RUN python -m compileall -q /opt/app /opt/venv

# ---------------------------------------------------------------- runtime
FROM python:3.13-slim-trixie@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7 AS runtime
# The app never installs packages; drop pip so it is neither attack surface nor scan noise.
RUN rm -rf /usr/local/lib/python3*/site-packages/pip* /usr/local/bin/pip* \
 && groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app

COPY --from=build /opt/venv /opt/venv
COPY --from=build /opt/app /opt/app

ENV PATH=/opt/venv/bin:$PATH \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080 \
    DRILL_HOOKS=off \
    HEALTH_FAIL_FILE=/tmp/health-fail

# Version last, so a new commit does not invalidate the layers above.
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

WORKDIR /opt/app
# Numeric UID so Kubernetes can verify runAsNonRoot without a securityContext override.
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["python", "-m", "service.main"]
