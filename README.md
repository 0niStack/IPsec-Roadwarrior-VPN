# ipsec-roadwarrior

IKEv2 remote-access VPN (strongSwan) for Ubuntu 24.04.
Server authenticates with a certificate from a private CA. Clients authenticate with
username/password (EAP-MSCHAPv2) or with a client certificate.

## Server

1. Edit `config.env`
   - `SERVER_FQDN` must resolve to the server and is what clients connect to
   - `LOCAL_TS=0.0.0.0/0` sends all client traffic through the VPN; use e.g. `10.0.0.0/16` for split tunnel
   - `NAT=no` if the internal network routes the pool back to this server
2. `sudo ./setup.sh`
3. `sudo ./add-user.sh jing`
4. Optional client cert: `sudo ./add-client-cert.sh laptop1`
5. `sudo ./verify.sh`

Firewall: UDP 500 and 4500 open to the internet, forwarded to the server if behind NAT.

Other scripts: `del-user.sh name`, `teardown.sh`.

## Clients

Give every client the CA certificate: `/etc/ipsec-rw-ca/ca.crt`

Server address: the value of `SERVER_FQDN`. Auth: username and password, or the `.p12` for certificate auth.

- iOS/macOS: install ca.crt, then Settings > VPN > Add > IKEv2, Remote ID = server FQDN, user authentication Username
- Android: strongSwan app, add profile, IKEv2 EAP (Username/Password), import ca.crt as CA
- Windows (PowerShell as admin):

      Import-Certificate -FilePath ca.crt -CertStoreLocation Cert:\LocalMachine\Root
      Add-VpnConnection -Name ABC -ServerAddress vpn.example.com -TunnelType Ikev2 -AuthenticationMethod MSChapv2 -EncryptionLevel Required
      Set-VpnConnectionIPsecConfiguration -ConnectionName ABC -AuthenticationTransformConstants GCMAES128 -CipherTransformConstants GCMAES128 -EncryptionMethod AES256 -IntegrityCheckMethod SHA256 -DHGroup Group14 -PfsGroup None -Force

- Linux: strongSwan with the same EAP settings, or NetworkManager-strongswan

## Troubleshooting

- Windows error 13801: server cert SAN does not match the address typed in the client
- `no trusted public key found`: client has no CA, or wrong cert
- `EAP_FAILURE`: wrong username or password
- Connected but no internet: forwarding, ufw route rules, or missing masquerade (`WAN_IF` wrong)
- Logs: `journalctl -u strongswan -f`
