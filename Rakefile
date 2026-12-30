require 'rake/testtask'

Rake::TestTask.new(:test) do |t|
  t.libs << 'test'
  t.pattern = 'test/**/*_test.rb'
  t.warning = false
end

task default: :test

desc 'Check that the tests catch each deliberate bug in test/mutations.yml'
task :mutations do
  require 'etc'
  require 'fileutils'
  require 'open3'
  require 'tmpdir'
  require 'yaml'
  require_relative 'test/support/mutation'
  require_relative 'test/support/mutation_run'

  root = __dir__
  mutations = YAML.load_file(File.join(root, 'test/mutations.yml')).map { |attributes| Mutation.new(attributes) }
  begin
    workers = MutationRun.workers(ENV['MUTATION_WORKERS'], processors: Etc.nprocessors, mutations: mutations.size)
  rescue ArgumentError => e
    abort e.message
  end

  output, status = MutationRun.run(%w[bundle exec rake test], root)
  abort "The tests fail without any deliberate bug, fix them first:\n#{output}" unless status.success?

  queue = Queue.new
  mutations.each { |mutation| queue << mutation }
  results = {}
  lock = Mutex.new

  # Each worker puts its bugs in its own copy of the project, so they can run
  # at the same time. The copies share the installed gems.
  Dir.mktmpdir do |tmp|
    threads = Array.new(workers) do |i|
      copy = File.join(tmp, i.to_s)
      FileUtils.mkdir_p(copy)
      (Dir.children(root) - %w[.git build vendor node_modules]).each { |entry| FileUtils.cp_r(File.join(root, entry), copy) }
      FileUtils.ln_s(File.join(root, 'vendor'), File.join(copy, 'vendor')) if File.exist?(File.join(root, 'vendor'))

      Thread.new do
        while (mutation = (queue.pop(true) rescue nil))
          result = begin
            _, status = mutation.apply(copy) { MutationRun.run(mutation.test_command, copy) }
            status.success? ? :survived : :caught
          rescue Mutation::NotApplicable => e
            e.message
          end
          lock.synchronize { results[mutation] = result }
        end
      end
    end
    threads.each(&:join)
  end

  mutations.each do |mutation|
    label = { caught: 'caught', survived: 'survived', nil => 'not run' }.fetch(results[mutation], 'stale')
    puts "#{label.ljust(9)} #{mutation.name}"
  end
  problems = MutationRun.problems(mutations, results)

  abort "\n#{problems.size} problem(s):\n#{problems.map { |p| "- #{p}" }.join("\n")}" if problems.any?
  puts "\nThe tests caught every deliberate bug."
end
