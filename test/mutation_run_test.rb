require 'test_helper'
require 'support/mutation'
require 'support/mutation_run'

class MutationRunTest < Minitest::Test
  def mutation(name)
    Mutation.new('name' => name, 'file' => 'code.rb', 'from' => 'a', 'to' => 'b')
  end

  def test_workers_defaults_to_the_number_of_processors
    assert_equal 8, MutationRun.workers(nil, processors: 8, mutations: 29)
  end

  def test_workers_uses_the_given_number
    assert_equal 3, MutationRun.workers('3', processors: 8, mutations: 29)
  end

  def test_workers_never_exceeds_the_number_of_mutations
    assert_equal 2, MutationRun.workers('16', processors: 8, mutations: 2)
  end

  def test_workers_rejects_zero_negative_and_non_numbers
    ['0', '-1', 'many', ''].each do |value|
      error = assert_raises(ArgumentError) { MutationRun.workers(value, processors: 8, mutations: 29) }
      assert_includes error.message, 'MUTATION_WORKERS'
    end
  end

  def test_problems_is_empty_when_every_mutation_was_caught
    caught = mutation('caught')

    assert_empty MutationRun.problems([caught], { caught => :caught })
  end

  def test_problems_lists_survivors_and_stale_entries
    survivor = mutation('survivor')
    stale = mutation('stale')

    problems = MutationRun.problems([survivor, stale], { survivor => :survived, stale => 'stale: text not found' })

    assert_equal ['survivor (code.rb): the tests still pass with this bug', 'stale: text not found'], problems
  end

  def test_problems_lists_mutations_that_never_ran
    skipped = mutation('skipped')

    assert_equal ['skipped (code.rb): did not run'], MutationRun.problems([skipped], {})
  end

  def test_run_gives_the_command_the_environment_from_before_bundler
    output, status = MutationRun.run(['ruby', '-e', 'print ENV.key?("BUNDLE_BIN_PATH")'], Dir.pwd)

    assert status.success?
    assert_equal 'false', output
  end

  def test_run_leaves_this_process_environment_alone
    before = ENV.to_h

    MutationRun.run(['ruby', '-e', ''], Dir.pwd)

    assert_equal before, ENV.to_h
  end
end
