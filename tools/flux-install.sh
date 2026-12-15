#!/usr/bin/env bash
# Installs Flux from deploy/flux-system of a checkout and hands the cluster over to it.
# Used by the node's user_data (first boot) and by CI (kind). After this, everything in
# the cluster comes from git: no further kubectl.
#
#   tools/flux-install.sh <repo-root>
#
# KUBECTL may name the client (the node uses "k3s kubectl").
set -euo pipefail

ROOT="${1:?usage: flux-install.sh <repo-root>}"
KUBECTL="${KUBECTL:-kubectl}"
DIR="$ROOT/deploy/flux-system"

k() { $KUBECTL "$@"; }

# 1. Controllers and CRDs only (gotk-components.yaml plus the digest pins), so the
#    CRDs exist before the GitRepository and Kustomizations that use them.
k kustomize "$DIR" > /tmp/flux-all.yaml
k apply --server-side --force-conflicts -f "$DIR/gotk-components.yaml" >/dev/null
k wait --for=condition=Established --timeout=120s \
  crd/gitrepositories.source.toolkit.fluxcd.io crd/kustomizations.kustomize.toolkit.fluxcd.io

# 2. Everything, with the digest-pinned images and the sync objects.
k apply --server-side --force-conflicts -f /tmp/flux-all.yaml
k -n flux-system rollout status deploy/source-controller --timeout=300s
k -n flux-system rollout status deploy/kustomize-controller --timeout=300s
echo "flux installed; syncing $(k -n flux-system get gitrepository project42 -o jsonpath='{.spec.url}')"
