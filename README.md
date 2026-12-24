# Booqable developer documentation

The source of [developers.booqable.com](https://developers.booqable.com): the documentation for the Booqable API and for building apps on Booqable. It's a static site built with [Middleman](https://middlemanapp.com/) on the [Slate](https://github.com/slatedocs/slate) template.

> ⚠️ API v4 is still under development.

## Pages

| Page | Source | What it is |
| --- | --- | --- |
| `/` | `source/index.html.md` | API v4 (public) |
| `/v4.html` | `source/v4.html.md` | API v4 (public) |
| `/internal.html` | `source/internal.html.md` | API v4, including resources that aren't public yet |
| `/v1.html` | `source/v1.html.md` | API v1 (legacy) |
| `/apps.html` | `source/apps.html.md` | Building apps for Booqable |
| `/next.html` | `source/next.html.md` | Overview of the documentation (work in progress) |
| `/llms.txt` | `source/llms.txt` | Index of the API v4 docs for LLMs |

Each page lists its sections in its front matter (`includes:`); they live in `source/includes/`.

### Generated content: edit it in booqable

`source/includes/v4/resources/` is generated from the booqable repository and committed here by Booqable Bot. Don't edit it by hand: the next update overwrites it. Change it in booqable instead:

- descriptions in `config/locales/docs/`
- examples, parameters and operations in `spec/docs/`
- app manifest schemas in `app/json_schemas/` (copied to `source/schemas/`, turned into `source/includes/schemas/` during the build)

When one of those changes on booqable's `main`, the `boomerang-docs` workflow regenerates the docs and pushes them to `master` here.

Everything else (the introduction, authentication, errors, v1 and the apps guide) is written by hand in this repository.

## Installation

You need [mise](https://mise.jdx.dev/getting-started.html), which installs the Ruby and Node versions in `mise.toml`. Node runs autoprefixer and Uglifier during the build.

```shell
git clone https://github.com/booqable/boomerang-api-documentation.git
cd boomerang-api-documentation
mise install
bundle install
```

## Running locally

```shell
bundle exec middleman server
```

Open http://localhost:4567. Pages reload when you change a file in `source/`.

## Building

```shell
bundle exec middleman build
```

The site ends up in `build/`.

## Tests

```shell
bundle exec rake test       # builds the site and checks every page, plus the Ruby helpers
bundle exec rake mutations  # checks the tests catch each deliberate bug in test/mutations.yml
```

The site test builds every page and checks links, ids, assets, compiled CSS and `llms.txt`. `test/known_issues.yml` lists broken links and duplicate ids it tolerates for now. They come from the generated v4 pages, so fix them in booqable and remove the entry here; the test fails when a listed issue is fixed, so the list can't go stale.

## Deploying

Merging to `master` deploys: the Deploy workflow builds the site and pushes it to the `gh-pages` branch, which GitHub Pages serves at developers.booqable.com. Pull requests run the Build and Mutation tests workflows.

## Security

See [SECURITY.md](SECURITY.md) to report a vulnerability.

## License

[Apache License 2.0](LICENSE).
