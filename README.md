### ⚠️ This API is still under development ⚠️

## Setup

Ruby and Node (used by the build to run autoprefixer and Uglifier) come from `mise.toml`:

```shell
mise install
bundle install
bundle exec middleman server  # http://localhost:4567
```

## Tests

```shell
bundle exec rake test       # builds the site and checks every page, plus the Ruby helpers
bundle exec rake mutations  # checks the tests catch each deliberate bug in test/mutations.yml
```

`test/known_issues.yml` lists broken links and duplicate ids the tests tolerate for now. They come from the v4 pages generated in the booqable repository, so fix them there and remove the entry here.
