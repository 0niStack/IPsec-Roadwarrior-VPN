# ipsec-roadwarrior

IKEv2 remote-access VPN (strongSwan) for Ubuntu 24.04.
The server authenticates with a certificate from a private CA. Clients authenticate with
username/password (EAP-MSCHAPv2) or with a client certificate.

## Server

1. Edit `config.env`
   - `SERVER_FQDN`: domain name or public IP that clients connect to
   - `SERVER_IP`: public IP of the server
   - `WAN_IF`: your network interface (check with `ip route show default`)
   - `LOCAL_TS=0.0.0.0/0` sends all client traffic through the VPN; use e.g. `10.0.0.0/16` for split tunnel
   - `NAT=no` if the internal network routes the pool back to this server
   - Quote values that contain spaces, e.g. `CA_CN="VPN Root CA"`
2. `sudo ./setup.sh`
3. `sudo ./add-user.sh jing`
4. Optional client cert: `sudo ./add-client-cert.sh laptop1`
5. `sudo ./verify.sh`

Firewall / security group: open UDP 500 and 4500 to `0.0.0.0/0`.
If the server is behind NAT, forward both ports to it.

Other scripts: `del-user.sh name`, `teardown.sh`.

## Clients

Give every client the CA certificate: `/etc/ipsec-rw-ca/ca.crt`

Server address: the value of `SERVER_FQDN`. Auth: username and password, or the `.p12` for certificate auth.

- iOS/macOS: install ca.crt, then Settings > VPN > Add > IKEv2, Remote ID = `SERVER_FQDN`, user authentication Username
- Android: strongSwan app, add profile, IKEv2 EAP (Username/Password), import ca.crt as CA
- Linux: strongSwan with the same EAP settings, or NetworkManager-strongswan
- Windows (PowerShell as admin, replace `SERVER_ADDRESS`):

```powershell
Import-Certificate -FilePath ca.crt -CertStoreLocation Cert:\LocalMachine\Root
Add-VpnConnection -Name ABC -ServerAddress SERVER_ADDRESS -TunnelType Ikev2 -AuthenticationMethod Eap -EncryptionLevel Required
Set-VpnConnectionIPsecConfiguration -ConnectionName ABC -AuthenticationTransformConstants GCMAES128 -CipherTransformConstants GCMAES128 -EncryptionMethod AES256 -IntegrityCheckMethod SHA256 -DHGroup Group14 -PfsGroup None -Force
```

## Troubleshooting

- Windows error 809: UDP 500/4500 blocked
- Windows error 13801: server cert not trusted, or its SAN doesn't match the server address
- Policy match error: check that connections are loaded (`sudo swanctl --list-conns`) and that proposals match the client
- `no trusted public key found`: client has no CA, or wrong cert
- `EAP_FAILURE`: wrong username or password
- Connected but no internet: forwarding, ufw route rules, or missing masquerade (`WAN_IF` wrong)
- Logs: `sudo journalctl -u strongswan -f`
