<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo-dark.svg">
    <img src="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo.svg" width="120" alt="Soaig">
  </picture>
</p>

# soaig-bench

[![Product: Soaig](https://img.shields.io/badge/product-Soaig-1B1F3B)](https://soaig.org)
[![CI](https://github.com/soaig-org/soaig-bench/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/soaig-org/soaig-bench/actions/workflows/ci.yml?query=branch%3Amain)

The benchmark of [Soaig](https://github.com/soaig-org/soaig-core), the minimalist API Gateway + APP Gateway + AI Gateway + WAF. Run it on your machine to check what we publish on the pages [Performance](https://soaig.org/performance/) and [Comparison](https://soaig.org/comparison/).

## Run it

Docker is the only requirement, with 4 CPUs or more.

```bash
./run.sh 30 5   # 5 rounds of 30 seconds
```

`run.sh` compares the throughput of Soaig and Kong on the same machine, with the same configuration and one after the other: one route without plugin, 100 routes without plugin, 100 routes with rate limiting, 100 routes with rate limiting and key authentication. Rate limiting counts on the node in both cases. Access logs are off.

The gateway, the upstream and the load generator run on separate CPUs, one for the first two and two for the last by default. Read the ratio, not the absolute numbers: they depend on the machine, and results from a laptop or a virtual machine vary by several percent.

What it does not measure: large bodies, slow upstreams, and hours of traffic.

| Variable | Default | Meaning |
| --- | --- | --- |
| `SOAIG_GATEWAY_IMAGE` | The version in [`common.sh`](common.sh) | Image of Soaig to measure |
| `GATEWAY_CPUS`, `UPSTREAM_CPUS`, `LOAD_CPUS` | `0`, `1`, `2,3` | CPUs of each part, such as `0-3,6`. `waf.sh` loads with the CPU `2` only |
| `CONNECTIONS` | `64` | Connections of the load generator |
| `MINIMUM` | `90` | `run.sh` fails when Soaig is under this percentage of Kong |
| `WORKERS` | `1` | Workers of Soaig in `waf.sh`. The other scripts start one for each CPU |

To measure a change of soaig-core, build its image first:

```bash
docker build -f ../soaig-core/docker/gateway.Dockerfile -t soaig-gateway ../soaig-core
SOAIG_GATEWAY_IMAGE=soaig-gateway ./run.sh 30 5
```

## Other gateways

`compare.sh` runs three of these scenarios, with 100 routes, on Soaig, Kong, Apache APISIX, Traefik, Tyk and Higress, all in their open source version:

```bash
./compare.sh 10 3
GATEWAYS="soaig traefik" ./compare.sh 10 3
```

Each gateway keeps its default settings, except for what makes the work the same: one worker for each CPU, no access log, no database, quotas counted on the node. Tyk needs a Redis for its keys. Higress runs from its all-in-one image without its console, and its part that prepares the configuration shares the CPUs of the gateway. Traefik has no API keys in its open source version, so it has no result in the last scenario. The last column is the number of CPUs that the gateway used: under the ones it was given, the load generator or the upstream was the limit.

We are not experts of the other gateways. If a setting is unfair to one of them, open an issue.

## Cost of TLS

`tls.sh` calls Soaig with and without TLS, on connections that stay open and on a new connection for each request:

```bash
UPSTREAM_CPUS=1,2 LOAD_CPUS=3-8 ./tls.sh 20 3
```

A handshake costs much more than the encryption of a request, and more to the client than to the gateway. Each round prints the CPUs that the gateway used: when it did not use all of its own, the load generator was the limit, and the result says nothing of Soaig.

## Cost of the firewall

`waf.sh` sends the same requests to a route without the plugin `waf` and to a route with it, in the mode that blocks. It installs the last version of the plugin from the [marketplace](https://github.com/soaig-org/soaig-marketplace), so it needs access to the Internet:

```bash
./waf.sh 15 3
```

With one connection, the difference between the two latencies is the time of an inspection. With 64, the throughput shows how many requests a CPU inspects. The engine shares the CPUs of the gateway, chosen with `GATEWAY_CPUS`.

## Results for the calculator

Each script ends with lines that start with `MEASURE`, except `compare.sh`. They feed the [calculator of soaig.org](https://soaig.org/sizing/), with the command `tools/abaques.py` of [soaig-docs](https://github.com/soaig-org/soaig-docs).

## Work on it

`./test.sh` runs each script on rounds of one second, and checks that every measure is there and that no request fails. CI does the same. Its numbers mean nothing.

To run the checks before each commit and push, install [lefthook](https://github.com/evilmartians/lefthook), then `lefthook install`. It uses `gitleaks`, `luacheck` and `shellcheck` when they are on your machine.

After a release of soaig-core, put its version and its digest in [`common.sh`](common.sh).

The scripts were in the folder `bench/` of soaig-core until version 0.11.0. To repeat an older measure exactly, take them there, at the tag of its version.

## License

[Apache 2.0](LICENSE)
