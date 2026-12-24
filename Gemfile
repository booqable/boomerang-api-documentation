ruby file: 'mise.toml'
source 'https://rubygems.org'

# Middleman
gem 'middleman', '~> 4.6'
gem 'middleman-syntax', '~> 3.2'
gem 'middleman-autoprefixer', '~> 3.0'
gem 'middleman-sprockets', '~> 4.1'
gem 'rouge', '~> 3.21'
gem 'redcarpet', '~> 3.6'
gem 'nokogiri', '~> 1.19'
gem 'sass'
gem 'webrick'

# No longer default gems from Ruby 3.4
gem 'mutex_m'
gem 'base64'
gem 'bigdecimal'
gem 'logger'
gem 'csv'
# Ruby 4 keeps only CGI's escape methods; rouge 3 calls CGI.parse, and
# middleman-syntax doesn't allow rouge 5, which stopped using it.
gem 'cgi'

group :test do
  gem 'minitest'
  gem 'rake'
end
