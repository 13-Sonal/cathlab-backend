ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.

# Load per-service credential files from .env.d/ (ignored by git).
# Order matters: later files override earlier ones for duplicate keys.
# Falls back silently if a file doesn't exist yet (e.g. in CI).
require "dotenv"
env_dir = File.expand_path("../.env.d", __dir__)
%w[aws database redis system app].each do |svc|
  path = File.join(env_dir, "#{svc}.env")
  Dotenv.load(path) if File.exist?(path)
end
