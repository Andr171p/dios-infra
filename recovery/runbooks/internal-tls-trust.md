# Runbook · trust DIOS internal CA (Stage / Demo TLS)

Services on the internal cluster can serve HTTPS with certificates from
`ClusterIssuer/dios-internal-ca`. Prefer HTTP + sslip.io first (see
`dios-deployments/docs/ADDRESSING.md`); enable TLS in env `defaults.yaml` when
clients trust this CA.

## Canonical URLs

| Env | Example |
| --- | --- |
| Stage Media | `https://media.stage.10.1.50.109.sslip.io/docs` |
| Demo Media | `https://media.demo.10.1.50.109.sslip.io/docs` |

Traefik should listen on **80/443** (K3s ServiceLB). If the Service is still
NodePort-only, apply the Traefik HelmChartConfig from the k3s Ansible role
(or the one-shot snippet in ADDRESSING.md).

## 1. Export the CA (from srv-ai01)

```bash
K="sudo /usr/local/lib/dios/bin/kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml"

$K -n cert-manager get clusterissuer dios-internal-ca
$K -n cert-manager get certificate dios-internal-ca

$K -n cert-manager get secret dios-internal-ca \
  -o jsonpath='{.data.ca\.crt}' | base64 -d > dios-internal-ca.crt

openssl x509 -in dios-internal-ca.crt -noout -subject -issuer -dates
```

Copy `dios-internal-ca.crt` to the workstation.

## 2. Trust the CA on Windows

1. Double-click `dios-internal-ca.crt` → **Install Certificate**.
2. Store location: **Local Machine** (admin) or Current User.
3. Place in: **Trusted Root Certification Authorities**.
4. Restart the browser.

```powershell
Import-Certificate -FilePath .\dios-internal-ca.crt `
  -CertStoreLocation Cert:\LocalMachine\Root
```

## 3. Name resolution

sslip.io resolves `*.10.1.50.109.sslip.io` → `10.1.50.109` — no hosts file.
If corp DNS blocks it, use the hosts fallback:

```text
10.1.50.109  media.stage.10.1.50.109.sslip.io
```

## 4. Verify

```powershell
curl.exe -vk https://media.stage.10.1.50.109.sslip.io/docs
# after CA trust:
curl.exe -v https://media.stage.10.1.50.109.sslip.io/docs
```

## Rollout order

1. HTTP swagger via sslip.io works.
2. Merge/push `dios-infra` internal-ca; Certificate Ready.
3. Flip `ingress.tls.enabled: true` in env defaults; wait for `*-tls` Secrets.
4. Import CA on clients.
5. Then enable product auto-promote.
