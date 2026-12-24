require 'test_helper'
require 'digest'
require 'pathname'
require 'tmpdir'
require 'middleman-core'
require File.join(ROOT, 'lib/jsonschema_to_markdown')

class JSONSchemaToMarkdownTest < Minitest::Test
  def generate(schema)
    MarkdownGenerator.generate_from(JSON.generate(schema))
  end

  def test_starts_with_a_reference_header_and_a_section_for_the_root_schema
    markdown = generate('description' => 'The app manifest.', 'properties' => {})

    assert markdown.start_with?("# Reference\n\n## `booqable.json`\n\nThe app manifest.\n")
  end

  def test_shows_an_example_and_a_table_of_the_properties
    markdown = generate(
      'required' => ['name'],
      'properties' => {
        'name' => { 'type' => 'string', 'description' => 'App name' },
        'version' => { 'type' => 'integer' }
      }
    )

    assert_includes markdown, %(```jsonc\n{\n  "name": "lorem ipsum",\n  "version": 42\n}\n```)
    assert_includes markdown, '| `name` | string | true | App name |'
    assert_includes markdown, '| `version` | integer | false |  |'
  end

  def test_uses_const_enum_examples_and_formats_for_example_values
    markdown = generate('properties' => {
      'kind' => { 'type' => 'string', 'const' => 'app' },
      'status' => { 'type' => 'string', 'enum' => %w[draft live] },
      'color' => { 'type' => 'string', 'examples' => ['#ff0000'] },
      'email' => { 'type' => 'string', 'format' => 'email' },
      'url' => { 'type' => 'string', 'format' => 'uri' }
    })

    assert_includes markdown, '"kind": "app"'
    assert_includes markdown, '"status": "draft"'
    assert_includes markdown, '"color": "#ff0000"'
    assert_includes markdown, '"email": "support@example.com"'
    assert_includes markdown, '"url": "https://example.com"'
    assert_includes markdown, '| `status` | one of: `draft`, `live` |'
    assert_includes markdown, '| `kind` | constant: `"app"` |'
  end

  def test_links_references_to_their_definition_section
    markdown = generate(
      'properties' => {
        'author' => { '$ref' => '#/definitions/Author' },
        'pages' => { 'type' => 'array', 'items' => { '$ref' => '#/definitions/Page' } }
      },
      'definitions' => {
        'Author' => { 'properties' => { 'name' => { 'type' => 'string' } } },
        'Page' => { 'properties' => {} }
      }
    )

    assert_includes markdown, '"author": { /* Author */ }'
    assert_includes markdown, '| `author` | [`Author`](#reference-author) |'
    assert_includes markdown, '| `pages` | array of [`Page`](#reference-page) |'
    assert_includes markdown, "## `Author`\n"
    assert_includes markdown, "## `Page`\n"
  end

  def test_describes_union_types_and_arrays_of_plain_values
    markdown = generate('properties' => {
      'value' => { 'type' => %w[string number] },
      'tags' => { 'type' => 'array', 'items' => { 'type' => 'string' } },
      'sizes' => { 'type' => 'array', 'items' => { 'enum' => %w[s m] } }
    })

    assert_includes markdown, '"value": "lorem ipsum"'
    assert_includes markdown, '| `value` | `string` \\| `number` |'
    assert_includes markdown, '| `tags` | array of string |'
    assert_includes markdown, '| `sizes` | array of one of: `s`, `m` |'
  end

  def test_escapes_pipes_in_descriptions_so_the_table_stays_intact
    markdown = generate('properties' => { 'mode' => { 'type' => 'string', 'description' => 'a | b' } })

    assert_includes markdown, '| a \\| b |'
  end

  def test_lists_the_alternatives_of_a_one_of_schema
    markdown = generate(
      'oneOf' => [
        { '$ref' => '#/definitions/Route' },
        { 'type' => 'string', 'examples' => ['/path'] },
        { 'properties' => { 'relative' => { 'type' => 'string', 'description' => 'A path' } } }
      ],
      'definitions' => { 'Route' => { 'properties' => {} } }
    )

    assert_includes markdown, "One of the following:\n"
    assert_includes markdown, '- [`Route`](#reference-route)'
    assert_includes markdown, '- A plain `string`, e.g. `"/path"`'
    assert_includes markdown, '- `{ "relative": "lorem ipsum" }` — `relative`: A path'
  end

  def test_shows_a_scalar_definition_with_its_allowed_values
    markdown = generate(
      'properties' => {},
      'definitions' => { 'Size' => { 'type' => 'string', 'enum' => %w[small large] } }
    )

    assert_includes markdown, "## `Size`\n\n```jsonc\n\"small\"\n```\n\nOne of: `small`, `large`"
  end

  def test_refuses_a_property_type_it_cannot_show_an_example_for
    error = assert_raises(RuntimeError) { generate('properties' => { 'odd' => { 'type' => 'null' } }) }

    assert_match(/Don't know how to generate example value/, error.message)
  end

  def test_refuses_an_unsupported_schema_source
    assert_raises(RuntimeError) { MarkdownGenerator.generate_from(42) }
  end

  def test_writes_the_markdown_next_to_the_other_includes
    Dir.mktmpdir do |root|
      File.write(File.join(root, 'app.json'), JSON.generate('properties' => {}))

      JSONSchemaMarkdownGenerator.new(output_dir: 'includes', root:, log: StringIO.new)
                                 .generate_markdown_for_json_schema('app.json')

      assert_equal MarkdownGenerator.generate_from(JSON.generate('properties' => {})),
                   File.read(File.join(root, 'includes/app.md'))
    end
  end

  def test_only_rewrites_the_markdown_when_the_schema_or_the_file_changed
    Dir.mktmpdir do |root|
      schema_path = File.join(root, 'app.json')
      markdown_path = File.join(root, 'includes/app.md')
      log = StringIO.new
      generator = JSONSchemaMarkdownGenerator.new(output_dir: 'includes', root:, log:)
      File.write(schema_path, JSON.generate('properties' => {}))

      generator.generate_markdown_for_json_schema('app.json')
      generator.generate_markdown_for_json_schema('app.json')
      assert_equal 1, log.string.scan('generate').size, 'rewrote an unchanged file'

      File.write(markdown_path, 'edited by hand')
      generator.generate_markdown_for_json_schema('app.json')
      refute_equal 'edited by hand', File.read(markdown_path)

      File.write(schema_path, JSON.generate('description' => 'New', 'properties' => {}))
      generator.generate_markdown_for_json_schema('app.json')
      assert_includes File.read(markdown_path), 'New'
    end
  end
end
