<p align="center">
  <a href="https://vials.blooddocs.dev"><img src="docs/assets/vial.svg" height="64" alt="A red vial, the Vials logo"></a>
</p>

<h1 align="center">Blood Vials</h1>

<p align="center">
  The package browser for the <a href="https://github.com/anomalyco/blood">Blood</a> programming language, live at <a href="https://vials.blooddocs.dev">vials.blooddocs.dev</a>.<br>
  Unofficial. Not affiliated with or endorsed by the Blood language project.
</p>

<p align="center">
  <a href="https://github.com/dbettin/blood-vial/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/dbettin/blood-vial/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/anomalyco/blood"><img alt="Blood 0.0.29" src="https://img.shields.io/badge/Blood-0.0.29-7f1d1d"></a>
  <a href="https://vials.blooddocs.dev"><img alt="About 16,000 packages" src="https://img.shields.io/badge/packages-~16%2C000-b91c1c"></a>
  <a href="#for-agents"><img alt="MCP 2026-07-28" src="https://img.shields.io/badge/MCP-2026--07--28-b91c1c"></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-444"></a>
</p>

<p align="center">
  <a href="https://vials.blooddocs.dev"><b>Browse packages</b></a> ·
  <a href="https://vials.blooddocs.dev/publish.html"><b>Publish a package</b></a> ·
  <a href="https://vials.blooddocs.dev/docs/"><b>Vials Docs</b></a> ·
  <a href="#for-agents"><b>For agents</b></a> ·
  <a href="#build-it"><b>Build it</b></a>
</p>

<p align="center">
  <a href="https://vials.blooddocs.dev"><img src="docs/assets/home.jpg" width="820" alt="The Vials home page: 16,258 packages, 92 that ship with Blood and the rest from GitHub, with filters and a card for each package showing its score"></a>
</p>

Blood has no central registry. A package is a folder in Blood's own repository or a Git repository on GitHub, and you add it with `blood pkg add`.

Vials finds those packages and gives each one a page. Each page shows the exact command, the permissions the package asks for, its README and its source.

About 16,000 packages are listed. 92 of them ship with Blood 0.0.29, and the rest come from about 4,700 GitHub repositories. An hourly job looks for new ones. Community packages are read as text and never compiled or run.

Blood's own packages, and community repositories listed in [`packages/data/api-docs.txt`](packages/data/api-docs.txt), also get an API reference under their README. [Vials Docs](https://vials.blooddocs.dev/docs/) writes it. You can run it on your own project for the same pages or a whole docs site.

## Scores

Each package gets a score from 0 to 100, made of seven checks you can repeat by reading its files. The scorer never compiles a package, so a high score doesn't mean it builds with the current Blood.

| Check | Points | Full marks for |
| --- | --- | --- |
| README | 15 | A README of 50 words or more |
| Doc comments | 30 | A `///` comment on every public item |
| Tests | 20 | One `test` block for every ten public items |
| Example | 10 | An `examples` folder, or a `blood` code block in the README |
| Release tag | 10 | A version tag such as `v0.1.0` |
| License | 10 | A license GitHub recognises |
| Recent | 5 | A commit in the last 180 days |

Every package page lists its score line by line. [How scores work](https://vials.blooddocs.dev/scoring.html) gives the exact rule, and `listing.score` is the code. Visitors can also rate a package from one to five stars, but ratings never change the score.

## For agents

Vials has its own MCP server at `https://vials.blooddocs.dev/mcp`. An agent can search packages, read a package's page and read its files. For packages with an API reference, it can look up the signature of any public item.

```sh
claude mcp add --transport http blood-packages https://vials.blooddocs.dev/mcp
```

[Vials' MCP page](https://vials.blooddocs.dev/mcp.html) has the setup for other clients.

| Tool | Returns |
| --- | --- |
| `search_packages` | Packages that match a query, best score first |
| `get_package` | A package's page as Markdown: the command, permissions, score and README |
| `list_source`, `read_source` | A package's files, and one file's text |
| `search_api`, `lookup_api`, `read_api` | Items from community packages' API reference |

Every page also has a Markdown copy, such as `/p/csv.md`. [`/llms.txt`](https://vials.blooddocs.dev/llms.txt) lists every package with its score, and [`/packages.json`](https://vials.blooddocs.dev/packages.json) has all their data.

## Build it

You need Blood 0.0.29 and Clang 16 or later. The page frame, the package list types, the API reference code and the API pages of Blood's own packages come from [blood-docs](https://github.com/dbettin/blood-docs), pinned as the submodule `blood-docs/`, so clone with it:

```sh
git clone --recurse-submodules https://github.com/dbettin/blood-vial && cd blood-vial
blood pkg fetch && blood test
blood run refresh.build.main -- packages dist
(cd apps/vials && blood run -- 4322 ../../dist ../../ratings.json /tmp/src)
```

Then open `http://localhost:4322`. [`packages/README.md`](packages/README.md) covers the scan, the hourly job and running it on a server.

| Folder | What's in it |
| --- | --- |
| `packages/` | The site's pages, data and assets |
| `apps/catalog` | Builds the pages |
| `apps/vials` | The server: pages, source browser, ratings and MCP |
| `apps/scout` | Finds packages on GitHub and reads their files |
| `apps/refresh` | The hourly job that runs the scan and rebuilds the site |
| `pkg/source` | The source browser, which other Blood sites can add |
| `deploy/` | The systemd units and install scripts for the server |

To pick up newer docs code, check out a newer commit in `blood-docs/` and commit the submodule.

## Issues

Report a problem with a package page, a score or the site in [this repository's issues](https://github.com/dbettin/blood-vial/issues). To get your own package listed or fix its page, see [Publish a package](https://vials.blooddocs.dev/publish.html).

## License

MIT. See [LICENSE](LICENSE). READMEs and source shown for community packages belong to their authors.
