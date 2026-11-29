account_id  = "d217ff666b47f078173f6b5f183e45c7"
tunnel_name = "home-pi-tunnel"
zone_name   = "thedc.space"

routes = [
  {
    hostname = "tv.thedc.space"
    service  = "https://tv.lan.17042021.xyz:443"
  },
  {
    hostname = "hub.thedc.space"
    service  = "http://192.168.1.4:80"
    origin_request = {
      no_tls_verify = true
    }
  },
]