# Unique header generation
require './lib/nesting_unique_head.rb'

# llms.txt support
require './lib/llms_txt.rb'

# Markdown
set :markdown_engine, :redcarpet
set :markdown,
    fenced_code_blocks: true,
    smartypants: true,
    disable_indented_code_blocks: true,
    prettify: true,
    strikethrough: true,
    tables: true,
    with_toc_data: true,
    no_intra_emphasis: true,
    renderer: NestingUniqueHeadCounter

# Assets
set :css_dir, 'stylesheets'
set :js_dir, 'javascripts'
set :images_dir, 'images'
set :fonts_dir, 'fonts'

# Activate the syntax highlighter
activate :syntax
ready do
  require './lib/monokai_sublime_slate.rb'
  require './lib/multilang.rb'
end

# Sprockets 4 hands .css.scss files over uncompiled; leave CSS to Middleman.
activate :sprockets do |c|
  c.supported_output_extensions = ['.js']
end

activate :autoprefixer do |config|
  config.browsers = ['last 2 version', 'Firefox ESR']
  config.cascade  = false
  config.inline   = true
end

# Github pages require relative links
activate :relative_assets
set :relative_links, true

# Build Configuration
configure :build do
  # We do want to hash woff and woff2 as there's a bug where woff2 will use
  # woff asset hash which breaks things. Trying to use a combination of ignore and
  # rewrite_ignore does not work as it conflicts weirdly with relative_assets. Disabling
  # the .woff2 extension only does not work as .woff will still activate it so have to
  # have both. See https://github.com/slatedocs/slate/issues/1171 for more details.
  activate :asset_hash, :exts => app.config[:asset_extensions] - %w[.woff .woff2]
  # If you're having trouble with Middleman hanging, commenting
  # out the following two lines has been known to help
  activate :minify_css
  activate :minify_javascript, compressor: -> { require 'uglifier'; ::Uglifier.new(harmony: true) }
  # activate :gzip
  activate :llms_txt
end

# Deploy Configuration
# If you want Middleman to listen on a different port, you can set that below
set :port, 4567

helpers do
  require './lib/toc_data.rb'
end

# Automatically generate reference markdown documentation from JSON schemas
require './lib/jsonschema_to_markdown.rb'
output_dir = 'source/includes/schemas'

if build?
  # The extension is more reliable during a build since the live collection might
  # not generate the markdown files in time.
  ::Middleman::Extensions.register(:jsonschema_to_markdown, JSONSchemaMarkdownGeneratorExtension)
  activate :jsonschema_to_markdown, output_dir:
else
  # Live collection so the markdown files are generated automatically during development.
  md_generator = JSONSchemaMarkdownGenerator.new(output_dir:)
  live {
    Dir["source/schemas/**/*.json"]
  }.each do |relative_path|
    md_generator.generate_markdown_for_json_schema(relative_path)
  end
end
