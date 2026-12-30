require 'test_helper'
require 'fileutils'
require 'pathname'
require 'tmpdir'
require 'yaml'
require 'middleman-core'
require File.join(ROOT, 'lib/llms_txt')

class LlmsTxtTest < Minitest::Test
  FakeApp = Struct.new(:root_path, :config)

  def setup
    @root = Pathname(Dir.mktmpdir)
    write 'source/v4.html.md', <<~MD
      ---
      includes:
        - v4/introduction
        - v4/resources/orders
        - v4/resources/customers
      ---
    MD
    write 'source/includes/v4/_introduction.md', "# Introduction\nSee [errors](#errors).\n"
    write 'source/includes/v4/_authentication.md', "# Authentication\n"
    write 'source/includes/v4/_errors.md', "# Errors\n"
    write 'source/includes/v4/resources/_orders.md', "# Orders\nSee [customers](#customers) and [v1](/v1.html).\n"
    write 'source/includes/v4/resources/_customers.md', "# Customers\n"
    write 'source/includes/v4/resources/_activity_logs.md', "# Internal only\n"
    write 'source/includes/apps/basics/_manifest.md', "# Manifest\nSee [webhooks](#interop-webhooks), [site](https://booqable.com) and [cdn](//cdn.example.com).\n"
    write 'source/includes/apps/capabilities/_intro.md', "# Capabilities intro\n"
    write 'source/includes/schemas/app-0-3-0.md', "# Reference\n"
    write 'build/llms.txt', "# Booqable\n"
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def write(path, content)
    @root.join(path).dirname.mkpath
    @root.join(path).write(content)
  end

  def build_output(path)
    @root.join('build', path).read
  end

  def run_after_build
    extension = LlmsTxtExtension.allocate
    app = FakeApp.new(@root, { build_dir: 'build' })
    extension.define_singleton_method(:app) { app }
    capture_io { extension.after_build(nil) }
  end

  def test_copies_the_app_partials_and_schema_docs_but_not_the_intros
    run_after_build

    assert_equal %w[app-0-3-0.md manifest.md], Dir.children(@root.join('build/apps')).sort
  end

  def test_copies_the_api_intro_and_only_the_public_resources
    run_after_build

    assert_equal %w[authentication.md customers.md errors.md introduction.md orders.md],
                 Dir.children(@root.join('build/api')).sort
  end

  def test_points_in_page_links_at_the_page_the_partial_belongs_to
    run_after_build

    assert_includes build_output('api/orders.md'), '[customers](https://developers.booqable.com/v4.html#customers)'
    assert_includes build_output('apps/manifest.md'), '[webhooks](https://developers.booqable.com/apps.html#interop-webhooks)'
  end

  def test_makes_root_relative_links_absolute_and_leaves_other_links_alone
    run_after_build

    assert_includes build_output('api/orders.md'), '[v1](https://developers.booqable.com/v1.html)'
    assert_includes build_output('apps/manifest.md'), '[site](https://booqable.com)'
    assert_includes build_output('apps/manifest.md'), '[cdn](//cdn.example.com)'
  end

  def test_appends_a_link_to_every_public_resource_to_llms_txt
    run_after_build

    assert_equal <<~TXT, build_output('llms.txt')
      # Booqable


      ## API Resources

      - [Customers](https://developers.booqable.com/api/customers.md)
      - [Orders](https://developers.booqable.com/api/orders.md)
    TXT
  end
end
