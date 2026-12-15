#!/bin/bash
# One-time cluster bootstrap: Cilium, then Argo CD, then the root Application.
# Run after `tofu apply` in tofu/talos, with the kubeconfig exported (see Reference.md).
#
# Both charts are the wrapper charts from k8s-apps/, rendered and applied directly, so the
# versions and values have one source of truth. Argo CD adopts both afterwards.
# Server-side apply because Argo CD's CRDs are too big for client-side apply's annotation.
set -euo pipefail
APPS_DIR=k8s-apps

# Set the working directory to always be the script directory.
cd "$(dirname "${BASH_SOURCE[0]}")"

for tool in helm kubectl; do
  command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done

# Nodes can't go Ready (and Argo CD can't run) without a CNI, so Cilium goes first.
# bootstrap=true skips the chart's CRs: their CRDs only exist once the Cilium operator runs.
echo "Installing Cilium..."
helm dependency build $APPS_DIR/cilium
helm template cilium $APPS_DIR/cilium --namespace kube-system --set bootstrap=true \
  | kubectl apply --server-side -f -
kubectl -n kube-system rollout status daemonset/cilium --timeout=10m
kubectl -n kube-system rollout status deployment/cilium-operator --timeout=10m

echo "Installing ArgoCD..."
kubectl create namespace argocd
helm dependency build $APPS_DIR/argocd
helm template argocd $APPS_DIR/argocd --namespace argocd \
  | kubectl apply --server-side -f -
kubectl -n argocd rollout status deployment/argocd-server --timeout=10m

# Create the app of apps. It lives in argocd/apps/ with the rest, so it manages itself
# from here on.
echo "Creating the app of apps..."
kubectl apply -f argocd/apps/homelab-app.yaml

# kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 --decode