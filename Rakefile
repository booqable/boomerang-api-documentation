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

  root = __dir__
  run = ->(command, dir) { Bundler.with_original_env { Open3.capture2e(*command, chdir: dir) } }

  output, status = run.call(%w[bundle exec rake test], root)
  abort "The tests fail without any deliberate bug, fix them first:\n#{output}" unless status.success?

  mutations = YAML.load_file(File.join(root, 'test/mutations.yml')).map { |attributes| Mutation.new(attributes) }
  queue = Queue.new
  mutations.each { |mutation| queue << mutation }
  results = {}
  lock = Mutex.new
  workers = [Integer(ENV.fetch('MUTATION_WORKERS', Etc.nprocessors)), mutations.size].min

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
            _, status = mutation.apply(copy) { run.call(mutation.test_command, copy) }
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

  problems = mutations.filter_map do |mutation|
    case (result = results[mutation])
    when :caught then puts "caught    #{mutation.name}"
    when :survived
      puts "survived  #{mutation.name}"
      "#{mutation.name} (#{mutation.file}): the tests still pass with this bug"
    else
      puts "stale     #{mutation.name}"
      result
    end
  end

  abort "\n#{problems.size} problem(s):\n#{problems.map { |p| "- #{p}" }.join("\n")}" if problems.any?
  puts "\nThe tests caught every deliberate bug."
end
