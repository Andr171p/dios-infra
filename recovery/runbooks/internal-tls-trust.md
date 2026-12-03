# Runbook · trust DIOS internal CA (Stage / Demo TLS)

Services on the internal cluster serve HTTPS with certificates issued by
`ClusterIssuer/dios-internal-ca`. Clients in the LAN must trust that CA and
resolve the service hostnames (DNS or hosts file).

## Canonical URLs

| Env | Example |
| --- | --- |
| Stage Media | `https://media.stage.dios.internal:30443/docs` |
| Demo Media | `https://media.demo.dios.internal:30443/docs` |

Traefik websecure NodePort is **30443** (HTTP remains on **30080**).

## 1. Export the CA (from srv-ai01)

```bash
K="sudo /usr/local/lib/dios/bin/kubectl --kubeconfig=/etc/rancher/k3s/k3s.yaml"

$K -n cert-manager get clusterissuer dios-internal-ca
$K -n cert-manager get certificate dios-internal-ca

$K -n cert-manager get secret dios-internal-ca \
  -o jsonpath='{.data.ca\.crt}' | base64 -d > dios-internal-ca.crt

# sanity
openssl x509 -in dios-internal-ca.crt -noout -subject -issuer -dates
```

Copy `dios-internal-ca.crt` to the RDP workstation (scp, shared folder, etc.).

## 2. Trust the CA on Windows (RDP PC)

1. Double-click `dios-internal-ca.crt` → **Install Certificate**.
2. Store location: **Local Machine** (needs admin) or Current User.
3. Place all certificates in: **Trusted Root Certification Authorities**.
4. Restart the browser.

PowerShell (admin):

```powershell
Import-Certificate -FilePath .\dios-internal-ca.crt `
  -CertStoreLocation Cert:\LocalMachine\Root
```

## 3. Name resolution (until internal DNS exists)

On the same Windows host, edit
`C:\Windows\System32\drivers\etc\hosts`:

```text
10.1.50.109  media.stage.dios.internal
10.1.50.109  media.demo.dios.internal
```

## 4. Verify

```powershell
curl.exe -vk https://media.stage.dios.internal:30443/docs
# after CA trust, omit -k:
curl.exe -v https://media.stage.dios.internal:30443/docs
```

Browser: `https://media.stage.dios.internal:30443/docs` — no certificate warning.

## Rollout order (first time)

1. Merge/push `dios-infra` (App `internal-ca` wave 25); wait Certificate Ready.
2. Merge/push `dios-deployments` Media Ingress TLS; wait Secret `media-tls`.
3. Import CA + hosts on clients.
4. Only then enable product auto-promote (`DEPLOYMENT_TOKEN` / Media CI promote job).
