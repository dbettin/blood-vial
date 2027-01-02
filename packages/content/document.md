---
title: Document your package
description: Vials Docs turns a Blood package's public items and /// comments into reference pages, the same pages Vials shows for packages with an API reference.
---

Vials Docs writes the API reference you see on Vials' package pages. It reads a package with the compiler's `blood map`, then writes a page for each package. Every public type and function on it shows its signature, its `///` comment, its example and a link to its line on GitHub.

## On Vials

A package gets an API reference here once its repository is listed in [`packages/data/api-docs.txt`](https://github.com/dbettin/blood-vial/blob/main/packages/data/api-docs.txt). Open a pull request that adds a line with your `owner/repo`. The hourly run then rebuilds the reference at the commit it scanned.

[Publish a package](publish.html) explains how a repository gets listed in the first place.

The reference goes under the README on the package's page. Agents connected to [Vials' MCP server](mcp.html) can find its items with `search_api` and read one with `lookup_api`.

## On your own machine

Build the `vials-docs` command once, then point it at your project:

```sh
git clone https://github.com/dbettin/blood-root && cd blood-root
blood pkg fetch && blood build vials_docs.cli.main -o vials-docs
./vials-docs ../mylib
```

It writes `../mylib/docs/api/`. Open `index.html` there to see the pages as they'll look here.

## A docs site of your own

`vials-docs` can also build a whole site: your README as the home page, your guides in the menu, and the API pages with search. `vials-docs serve` hosts it with an MCP server at `/docs/mcp`. [mcp.blooddocs.dev](https://mcp.blooddocs.dev) is one such site.

Once your site is live, add a line with your `owner/repo` and its address to [`packages/data/docs-sites.txt`](https://github.com/dbettin/blood-vial/blob/main/packages/data/docs-sites.txt). Each of your package pages here then gets a Docs site button that opens the package's page on your site.

Every page it writes ends with a Made with Vials badge. `--no-badge` leaves it out.

The [Vials Docs guide](https://vials.blooddocs.dev/docs/) lists every flag, with the guides, the MCP server and the badge.
