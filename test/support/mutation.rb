# A deliberate bug: replaces +from+ with +to+ in +file+ for as long as a block
# runs. If the tests still pass with the bug in place, they don't cover that
# behaviour. See test/mutations.yml and `rake mutations`.
class Mutation
  class NotApplicable < StandardError; end

  attr_reader :name, :file

  def initialize(attributes)
    @name = attributes.fetch('name')
    @file = attributes.fetch('file')
    @from = attributes.fetch('from')
    @to = attributes.fetch('to')
    @test = attributes['test']
  end

  # The tests that must catch this bug: one test file when given, so a unit
  # test proves it covers the code, otherwise the whole suite.
  def test_command
    @test ? ['bundle', 'exec', 'ruby', '-Itest', @test] : %w[bundle exec rake test]
  end

  def apply(root = '.')
    path = File.expand_path(file, root)
    original = File.read(path)
    count = original.scan(@from).size
    unless count == 1
      raise NotApplicable, "#{name}: expected the text once in #{file}, found it #{count} times"
    end

    File.write(path, original.sub(@from) { @to })
    yield
  ensure
    File.write(path, original) if original && count == 1
  end
end
