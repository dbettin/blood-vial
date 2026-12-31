# Building and running Vials

The [README](../README.md) says what Vials is. This guide covers the scan that finds packages, the page build, and the server and hourly job on a Linux machine.

## Build

The tools are written in Blood 0.0.28, and the site lists the packages that ship with it. You need [Blood](https://github.com/anomalyco/blood#get-started), plus `git` and a signed-in `gh` to gather community packages.

The site's programs are `apps/vials`, `apps/refresh`, `apps/catalog` and `apps/scout`, with `pkg/source` for the source browser. They use four packages from the docs site, [blood-docs](https://github.com/dbettin/blood-docs), which the submodule `blood-docs/` pins at one commit:

- `listing` holds the package list and the score.
- `manual` and `chrome` highlight code, turn Markdown into pages and draw the frame around every page.
- `reference` writes the API pages of community packages.

Clone with `git clone --recurse-submodules`, or run `git submodule update --init` after a plain clone. To take newer docs code, check out a newer commit in `blood-docs/` and commit the submodule.

Run these from the repository root:

```sh
blood test                                                         # every test in the repository
blood run refresh.gen.main -- blood packages CHECKOUT              # Blood's own packages into data/blood.json
blood run refresh.gen.main -- community packages CACHE             # GitHub packages into data/community.json
blood run refresh.gen.main -- source packages SRC CHECKOUT CACHE   # package files for the source browser
blood run refresh.build.main -- packages                           # the site into packages/dist/
(cd apps/vials && blood run -- 4322 ../../packages/dist ../../packages/ratings.json SRC)
```

| Argument | What it is |
|---|---|
| `CHECKOUT` | The Blood repository at the `v0.0.28` tag. |
| `CACHE` | A trimmed clone of each community repository, about 2 GB in all. It keeps only folders and `.blood` and Markdown files, plus a note of the commit, so a repository that hasn't changed isn't cloned again. |
| `SRC` | Each package's `.blood` and Markdown files at the commit the site read, copied by `source`. It stays out of git. Files over 1 MB and anything that isn't a regular file are left out. |

`community ../.. CACHE --only owner/repo` refreshes one repository.

| Package | What it does |
|---|---|
| `pkg/listing` | The `Listing` record and the score |
| `pkg/source` | The source browser, a package of its own that any `http` server can add: see [its README](../pkg/source/README.md) |
| `apps/scout` | Finds and reads packages into `data/` |
| `apps/catalog` | Markdown to HTML, package pages, search indexes, `packages.json`, `llms.txt` |
| `apps/vials` | The web server, the source browser at `/src/` and the ratings API |
| `apps/refresh` | The hourly refresh: scan, copy source, build, swap in |

`gen/pkg/` holds the API reference of the packages that ship with Blood 0.0.28. `extract packages` writes it from a checkout of Blood at that tag. It runs `blood map` on one folder of `pkg/` at a time, because mapping all of it at once needs more than 7 GB of memory.

The hourly job doesn't regenerate `gen/pkg/`. Its items are laid out by `pkg/bloodroot`, the layout the std reference uses, with the examples in `../examples/pkg/`.

`gen/api/OWNER/REPO/` holds the API reference of community packages whose repositories are listed in `data/api-docs.txt`. The hourly job rewrites it with `pkg/reference`, which clones each repository at the commit the scan read and reads it with `blood map`. The hourly job on the server runs it.

That is the one place the job runs the compiler on someone else's code. A repository is read only after someone adds it to the list. Its doc comments are marked as unreviewed, so their raw HTML is dropped, as a README's is.

Examples come from the repository's `examples/api/`, or from `../examples/api/OWNER/REPO/` when it has none.

The browser scripts in `assets/` are plain JavaScript. `site.css` and the fonts come from the docs site.

## Run it on a server

Build the binaries with `blood build vials.main -o vials` in `apps/vials` and `blood build refresh.main -o refresh` in `apps/refresh`.

- Serve with `vials PORT DIST RATINGS SRC`. `$PORT` overrides the port. Keep `RATINGS` outside `dist/`. To serve the site under a path such as `/vials/`, set `BASE=/vials` for both the build and the server. The live site sits at the root of its host and sets no `BASE`.
- Ratings are limited to 30 per client an hour. Set `RATE_LIMIT` (count) and `RATE_WINDOW` (seconds) to change that. The server counts a client by the last address in `X-Forwarded-For`, which exe.dev's proxy appends, so run it behind that proxy or another one that appends the visitor's address.
- Refresh with `refresh SITE CHECKOUT CACHE SRC DIST`, where `SITE` is a writable copy of this folder. It needs `git` and `gh` with a GitHub token. It never commits: the data it writes stays on the host, and `packages/data/` in git changes only when someone commits a snapshot. It builds everything next to the live folders and swaps each one in at once. When a scan finds more than a tenth fewer packages than the last one, it stops and leaves the site as it was. Restart `vials` afterwards, since it reads `DIST` when it starts.
- MCP answers at `/mcp`. It refuses `Host` names other than loopback ones and those in `MCP_HOSTS`, a comma-separated list such as `vials.blooddocs.dev,blooddocs.dev`, so list the server's public name there. A browser request whose `Origin` isn't loopback or in `MCP_ORIGINS`, such as `https://vials.blooddocs.dev`, gets 403, so list the site's own origin there for its pages to call MCP.
- Std items and signatures in API pages link to the docs at blooddocs.dev, or to the site in `DOCS_URL`. A copy built under a `BASE` links the docs on its own host instead.
- The look and the reference layout come from the docs site: `assets/site.css`, `assets/reference.js`, the fonts and the logo, plus `gen/std/index.json` for links. The build takes them from `blood-docs/`, or from `SITE/shared` on a server. [`deploy/pack-packages.sh`](../deploy/pack-packages.sh) packs everything a server needs.

[`deploy/`](../deploy/) has the systemd units for an exe.dev VM:

- the server, on port 8100 at the root, which the docs server forwards vials.blooddocs.dev to
- a timer that runs the job every hour and then restarts the server

A run takes about ten minutes once the cache is full. The first one clones every repository and takes about half an hour. The timer skips an hour while a run is still going. The job reads its token from `/etc/blood-packages/github.env`.
