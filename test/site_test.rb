require 'test_helper'
require 'open3'
require 'yaml'
require 'support/site_checks'

# Builds the site once and checks every page it generates, plus llms.txt.
class SiteTest < Minitest::Test
  BUILD_DIR = File.join(ROOT, 'build')
  SOURCE_DIR = File.join(ROOT, 'source')
  KNOWN_ISSUES = YAML.load_file(File.join(ROOT, 'test/known_issues.yml'))

  # Runs outside this process's Bundler environment, which can point at a
  # different Bundler than the one the build needs (it does in CI).
  def self.build!
    @build ||= Bundler.with_original_env do
      Dir.chdir(ROOT) { Open3.capture2e('bundle', 'exec', 'middleman', 'build', '--clean') }
    end
  end

  # Source pages (not layouts or partials) and the HTML file each becomes.
  def self.pages
    Dir.glob('*.html.*', base: SOURCE_DIR).to_h { |source| [source, source[/\A.+?\.html/]] }
  end

  def setup
    output, status = self.class.build!
    flunk "middleman build failed:\n#{output}" unless status.success?
  end

  def each_page
    self.class.pages.each do |source, built|
      path = File.join(BUILD_DIR, built)
      assert File.exist?(path), "#{source} did not build to #{built}"

      yield built, File.read(path), source
    end
  end

  def front_matter(source)
    YAML.safe_load(File.read(File.join(SOURCE_DIR, source)).split(/^---\s*$/)[1]) || {}
  end

  # Fails on a problem that is not in test/known_issues.yml, and on a listed
  # one that is gone.
  def assert_only_known(page, kind, found)
    known = KNOWN_ISSUES.dig(page, kind) || []

    assert_empty found - known, "#{page}: new #{kind.tr('_', ' ')}"
    assert_empty known - found, "#{page}: fixed, remove these #{kind.tr('_', ' ')} from test/known_issues.yml"
  end

  # Partials can be named with or without the underscore and extensions.
  def include_path(name)
    dir, base = File.split(name)

    Dir.glob(File.join(SOURCE_DIR, 'includes', dir, "{_,}#{base}{,.md,.html.md}")).find { |path| File.file?(path) }
  end

  def test_builds_the_known_pages
    assert_equal %w[apps.html index.html internal.html next.html v1.html v4.html], self.class.pages.values.sort
  end

  def test_has_no_new_links_to_missing_sections
    each_page { |page, html| assert_only_known(page, 'broken_anchors', SiteChecks.broken_anchors(html)) }
  end

  def test_has_no_new_duplicate_ids
    each_page { |page, html| assert_only_known(page, 'duplicate_ids', SiteChecks.duplicate_ids(html)) }
  end

  def test_has_every_stylesheet_script_and_image_it_refers_to
    each_page { |page, html| assert_empty SiteChecks.missing_assets(html, BUILD_DIR), page }
  end

  def test_links_to_local_assets_relatively
    each_page { |page, html| assert_empty SiteChecks.root_relative_assets(html), page }
  end

  # Hashed file names make browsers fetch the new CSS and JS after a deploy.
  def test_links_to_fingerprinted_stylesheets_and_scripts
    each_page { |page, html| assert_empty SiteChecks.unfingerprinted_assets(html), page }
  end

  def test_compiles_the_stylesheets
    css_files = Dir.glob(File.join(BUILD_DIR, 'stylesheets/*.css'))
    refute_empty css_files

    css_files.each do |file|
      css = File.read(file)
      refute_match(/^\s*@import\s|^\s*\/\/|\$[a-z-]+\s*:/, css, "#{File.basename(file)} still contains SCSS")
      assert_includes css, '.content', "#{File.basename(file)} is missing the page styles"
    end
  end

  def test_uses_the_title_from_the_front_matter
    each_page do |page, html, source|
      title = front_matter(source)['title'] || 'API Documentation'

      assert_includes html, "<title>#{title}</title>", page
    end
  end

  def test_renders_every_included_section
    each_page do |page, html, source|
      headers = Nokogiri::HTML(html).css('h1, h2, h3, h4, h5, h6').map { |h| h.text.strip }

      Array(front_matter(source)['includes']).each do |name|
        path = include_path(name)
        assert path, "#{page}: the include #{name} has no file"

        title = File.read(path)[/^#+ (.+)$/, 1]&.gsub(/[`*]/, '')&.strip
        assert_includes headers, title, "#{page}: the #{name} include is missing" if title
      end
    end
  end

  def test_adds_language_tab_classes_to_code_blocks
    html = File.read(File.join(BUILD_DIR, 'v4.html'))

    assert_match(/class="highlight shell tab-shell"/, html)
  end

  def test_llms_txt_lists_every_public_resource
    resources_section = File.read(File.join(BUILD_DIR, 'llms.txt')).split("## API Resources", 2)[1]
    assert resources_section, 'llms.txt has no API Resources section'

    listed = resources_section.scan(%r{\(https://developers\.booqable\.com/api/([^)]+)\)}).flatten
    public_resources = front_matter('v4.html.md')['includes'].grep(%r{\Av4/resources/}).map { |n| "#{File.basename(n)}.md" }

    assert_equal public_resources.sort, listed.sort
  end

  def test_llms_txt_links_only_to_markdown_files_that_exist
    links = File.read(File.join(BUILD_DIR, 'llms.txt')).scan(%r{\(https://developers\.booqable\.com/((?:api|apps)/[^)]+\.md)\)}).flatten
    refute_empty links

    links.each { |file| assert File.exist?(File.join(BUILD_DIR, file)), "llms.txt links to #{file}, which the build doesn't have" }
  end

  def test_copied_markdown_files_have_no_in_page_links_left
    files = Dir.glob(File.join(BUILD_DIR, '{api,apps}/*.md'))
    refute_empty files

    files.each { |file| refute_includes File.read(file), '](#', "#{file} still has an in-page link" }
  end
end
