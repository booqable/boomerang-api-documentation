require 'test_helper'
require 'middleman-core'
require 'middleman-core/renderers/redcarpet'
require File.join(ROOT, 'lib/nesting_unique_head')

class NestingUniqueHeadTest < Minitest::Test
  def setup
    NestingUniqueHeadCounter.class_variable_set(:@@headers_history, {})
  end

  def render(markdown)
    Redcarpet::Markdown.new(NestingUniqueHeadCounter.new).render(markdown)
  end

  def test_uses_the_parameterized_text_as_the_id_of_a_top_level_header
    assert_equal "<h1 id='orders'>Orders</h1>", render('# Orders').strip
  end

  def test_prefixes_headers_with_the_ids_of_their_parents
    html = render("# Orders\n\n## List orders\n\n### Request")

    assert_includes html, "<h2 id='orders-list-orders'>"
    assert_includes html, "<h3 id='orders-list-orders-request'>"
  end

  def test_gives_repeated_headers_under_different_parents_different_ids
    html = render("# Orders\n\n## Fields\n\n# Customers\n\n## Fields")

    assert_includes html, "<h2 id='orders-fields'>"
    assert_includes html, "<h2 id='customers-fields'>"
  end

  def test_strips_html_tags_from_the_header_itself
    assert_includes render("# Orders\n\n## The <code>order</code> object"), "id='orders-the-order-object'"
  end

  def test_carries_parents_over_to_the_next_include
    render('# Orders')

    assert_includes render('## Fields'), "id='orders-fields'"
  end
end
