let url = WebAPI.URL.make(~url="https://example.com/")

let fabricated: WebAPI.URL.t = {
  href: url.href,
  origin: url.origin,
  protocol: url.protocol,
  username: url.username,
  password: url.password,
  host: url.host,
  hostname: url.hostname,
  port: url.port,
  pathname: url.pathname,
  search: url.search,
  searchParams: url.searchParams,
  hash: "#details",
}
