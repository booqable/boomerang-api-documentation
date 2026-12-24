require 'test_helper'
require 'tmpdir'
require 'support/mutation'

class MutationTest < Minitest::Test
  def with_file(content)
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'code.rb')
      File.write(path, content)
      yield path
    end
  end

  def test_applies_the_change_while_the_block_runs_and_restores_the_file_after
    with_file("count > 1\n") do |path|
      mutation = Mutation.new('name' => 'never dedupe', 'file' => path, 'from' => 'count > 1', 'to' => 'false')

      inside = mutation.apply { File.read(path) }

      assert_equal "false\n", inside
      assert_equal "count > 1\n", File.read(path)
    end
  end

  def test_restores_the_file_when_the_block_raises
    with_file("count > 1\n") do |path|
      mutation = Mutation.new('name' => 'x', 'file' => path, 'from' => 'count > 1', 'to' => 'false')

      assert_raises(RuntimeError) { mutation.apply { raise 'boom' } }
      assert_equal "count > 1\n", File.read(path)
    end
  end

  def test_refuses_a_change_whose_text_is_not_in_the_file
    with_file("count > 1\n") do |path|
      mutation = Mutation.new('name' => 'stale', 'file' => path, 'from' => 'count > 2', 'to' => 'false')

      error = assert_raises(Mutation::NotApplicable) { mutation.apply { flunk 'block ran' } }
      assert_match(/stale/, error.message)
    end
  end

  def test_refuses_a_change_whose_text_is_in_the_file_more_than_once
    with_file("count > 1\ncount > 1\n") do |path|
      mutation = Mutation.new('name' => 'ambiguous', 'file' => path, 'from' => 'count > 1', 'to' => 'false')

      assert_raises(Mutation::NotApplicable) { mutation.apply { flunk 'block ran' } }
      assert_equal "count > 1\ncount > 1\n", File.read(path)
    end
  end

  def test_applies_the_change_inside_the_given_root
    Dir.mktmpdir do |root|
      File.write(File.join(root, 'code.rb'), "count > 1\n")
      mutation = Mutation.new('name' => 'x', 'file' => 'code.rb', 'from' => 'count > 1', 'to' => 'false')

      inside = mutation.apply(root) { File.read(File.join(root, 'code.rb')) }

      assert_equal "false\n", inside
      assert_equal "count > 1\n", File.read(File.join(root, 'code.rb'))
    end
  end

  def test_runs_the_whole_suite_by_default
    mutation = Mutation.new('name' => 'x', 'file' => 'code.rb', 'from' => 'a', 'to' => 'b')

    assert_equal %w[bundle exec rake test], mutation.test_command
  end

  def test_runs_only_the_given_test_file
    mutation = Mutation.new('name' => 'x', 'file' => 'code.rb', 'from' => 'a', 'to' => 'b', 'test' => 'test/toc_data_test.rb')

    assert_equal %w[bundle exec ruby -Itest test/toc_data_test.rb], mutation.test_command
  end
end
