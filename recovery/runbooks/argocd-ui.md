# Runbook · Argo CD UI via sslip.io

## URL

```text
http://argocd.ops.10.1.50.109.sslip.io:30080
```

Login: `admin`  
Password:

```bash
sudo k3s kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d; echo
```

GitOps source: `kubernetes/platform/argocd-ui` (Application `argocd-ui`).

## One-shot if the Application is not synced yet

```bash
K="sudo k3s kubectl"

$K -n argocd patch configmap argocd-cmd-params-cm --type merge \
  -p '{"data":{"server.insecure":"true"}}'

$K -n argocd patch configmap argocd-cm --type merge \
  -p '{"data":{"url":"http://argocd.ops.10.1.50.109.sslip.io:30080"}}'

$K -n argocd rollout restart deploy/argocd-server
$K -n argocd rollout status deploy/argocd-server --timeout=120s

$K apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: argocd-server
  namespace: argocd
  annotations:
    traefik.ingress.kubernetes.io/router.entrypoints: web
spec:
  ingressClassName: traefik
  rules:
    - host: argocd.ops.10.1.50.109.sslip.io
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: argocd-server
                port:
                  name: http
EOF
```

Then open the URL above from the RDP/LAN client.
