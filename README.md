# Still
## Elixir release fixture for Still integration tests

A minimal Elixir + Plug + Bandit app used as a real deployment target in Still's integration tests. Still is a deployment platform for bare-metal Linux servers, and its tests need a real Elixir release to unpack, run under systemd, health-check, and flip through Caddy. This is that fixture.

Two flavors (A and B) are published per tag. They are byte-for-byte identical except for a version string in the HTTP response body, so tests can assert that a blue/green switch actually changed which version is serving traffic.

## Routes

- `GET /` → `200`, body `still-fixture-plug vA` (or `vB`)
- `GET /health` → `200`, body `ok`, `content-type: text/plain`

`PORT` selects the listen port (default `4000`). The release also starts distributed Erlang under a per-slot node name assembled from `STILL_APPLICATION`, `STILL_TARGET_SLOT`, and `STILL_NODE_HOST` — Still injects these per slot so blue and green don't claim the same node during a flip (see `rel/env.sh.eex`).

## A/B variants

The version letter is a **compile-time constant** baked into the release via the `FIXTURE_VARIANT` env var, read at compile time:

```elixir
@variant System.get_env("FIXTURE_VARIANT", "A")
```

Building vA and vB from the same source means running `mix release` twice with different env values — see `.github/workflows/release.yml` for the canonical recipe.

## Build locally

```sh
mix deps.get

FIXTURE_VARIANT=A MIX_ENV=prod mix release --overwrite
# tarball: _build/prod/elixir_release-0.1.0.tar.gz
# binary:  _build/prod/rel/elixir_release/bin/elixir_release

MIX_ENV=prod mix clean
FIXTURE_VARIANT=B MIX_ENV=prod mix release --overwrite
```

`mix clean` between variants is mandatory — `FIXTURE_VARIANT` is read at compile time via a module attribute, and mix's incremental compiler won't notice that the env var changed if source files haven't been touched. Skip the clean and you'll get two tarballs with the same variant baked in.

Run it (the node name is built from the Still slot vars, so set them for a standalone run):

```sh
STILL_APPLICATION=elixir_release STILL_TARGET_SLOT=blue STILL_NODE_HOST=127.0.0.1 \
  PORT=4001 _build/prod/rel/elixir_release/bin/elixir_release start
```

Then:

```sh
curl -sS localhost:4001/        # => still-fixture-plug vA
curl -sS localhost:4001/health  # => ok
```

## Releases

Push a tag matching `v*`. GitHub Actions builds both variants and publishes them as assets on the GitHub Release:

- `elixir_release-vA-<tag>.tar.gz`
- `elixir_release-vB-<tag>.tar.gz`

Still pins to a tag and downloads both tarballs at test setup.
