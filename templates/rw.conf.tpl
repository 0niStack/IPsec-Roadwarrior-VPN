connections {
  rw-eap {
    version = 2
    local_addrs = %any
    pools = rw-pool
    send_certreq = no
    dpd_delay = 30s
    local {
      auth = pubkey
      certs = server.crt
      id = ${SERVER_FQDN}
    }
    remote {
      auth = eap-mschapv2
      eap_id = %any
    }
    children {
      net {
        local_ts = ${LOCAL_TS}
        dpd_action = clear
      }
    }
  }
  rw-cert {
    version = 2
    local_addrs = %any
    pools = rw-pool
    send_certreq = no
    dpd_delay = 30s
    local {
      auth = pubkey
      certs = server.crt
      id = ${SERVER_FQDN}
    }
    remote {
      auth = pubkey
      cacerts = ca.crt
    }
    children {
      net {
        local_ts = ${LOCAL_TS}
        dpd_action = clear
      }
    }
  }
}
pools {
  rw-pool {
    addrs = ${POOL}
    dns = ${DNS}
  }
}
