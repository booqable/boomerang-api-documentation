require 'open3'

# The parts of `rake mutations` that decide how it runs and what it reports.
module MutationRun
  module_function

  # How many mutations run at the same time: MUTATION_WORKERS, or one per
  # processor, and never more than there are mutations.
  def workers(value, processors:, mutations:)
    count = value.nil? ? processors : Integer(value, exception: false)
    unless count&.positive?
      raise ArgumentError, "MUTATION_WORKERS must be a positive number, got #{value.inspect}"
    end

    [count, mutations].min
  end

  # Runs +command+ in +dir+ with the environment from before Bundler loaded,
  # so the command starts its own bundle. The environment goes to the
  # command only: Bundler.with_original_env would swap ENV for the whole
  # process while other workers start their commands.
  def run(command, dir)
    Open3.capture2e(Bundler.original_env, *command, chdir: dir, unsetenv_others: true)
  end

  # What went wrong, one line per mutation: a bug the tests missed, an entry
  # that no longer matches the code, or a mutation that never ran.
  def problems(mutations, results)
    mutations.filter_map do |mutation|
      case (result = results[mutation])
      when :caught then nil
      when :survived then "#{mutation.name} (#{mutation.file}): the tests still pass with this bug"
      when nil then "#{mutation.name} (#{mutation.file}): did not run"
      else result
      end
    end
  end
end
