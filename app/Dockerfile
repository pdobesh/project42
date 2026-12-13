# No "# syntax=" line on purpose: it would pull a Dockerfile frontend by tag at build
# time. The frontend built into the pinned BuildKit (see app.yml) is used instead.
#
# Bases pinned by digest, written out in the FROM lines so Dependabot can bump them.
# Both are Python 3.13, so bytecode compiled in the build stage is valid at runtime.

# ---------------------------------------------------------------- build
FROM python:3.13-slim-trixie@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7 AS build
ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /build
COPY requirements.txt .
# Plain directory instead of a venv: a venv's interpreter symlink would point at
# /usr/local/bin/python, which does not exist in the runtime image.
RUN pip install --require-hashes --no-deps --target /opt/app/deps -r requirements.txt
COPY service/ /opt/app/service/
# Precompile now: at runtime the filesystem is read-only.
RUN python -m compileall -q /opt/app

# ---------------------------------------------------------------- runtime
# Distroless: Python and its runtime libraries only. No shell, no package manager,
# no util-linux, perl or ncurses, so far less to scan and nothing to exec into.
FROM gcr.io/distroless/python3-debian13:nonroot@sha256:ea9e345788506e3b546f48ac256f461ab4c98bd08360878ae27fb1ec500304f0 AS runtime

COPY --from=build /opt/app /opt/app

ENV PYTHONPATH=/opt/app/deps:/opt/app \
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
ENTRYPOINT ["/usr/bin/python3", "-m", "service.main"]
