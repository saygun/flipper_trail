# frozen_string_literal: true

require_relative 'lib/flipper_trail/version'

Gem::Specification.new do |spec|
  spec.name        = 'flipper_trail'
  spec.version     = FlipperTrail::VERSION
  spec.authors     = ['Saygun Icyuz']
  spec.email       = ['saygunicyuz@gmail.com']
  spec.summary     = 'Audit trail of Flipper feature-flag changes (who, what, when, before/after).'
  spec.description = 'FlipperTrail records an append-only audit trail of Flipper feature-flag ' \
                     'changes via an adapter decorator: the acting user, the operation, and the ' \
                     'before/after state. Storage backends for ActiveRecord and Mongoid. ' \
                     'Not affiliated with Flipper or Flipper Cloud.'
  spec.homepage    = 'https://github.com/saygunicyuz/flipper_trail'
  spec.license     = 'MIT'
  spec.required_ruby_version = '>= 3.1'

  spec.metadata['homepage_uri']          = spec.homepage
  spec.metadata['source_code_uri']       = "#{spec.homepage}/tree/main"
  spec.metadata['changelog_uri']         = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata['bug_tracker_uri']       = "#{spec.homepage}/issues"
  spec.metadata['documentation_uri']     = 'https://rubydoc.info/gems/flipper_trail'
  spec.metadata['rubygems_mfa_required'] = 'true'

  # Ship only the files that make up the gem: everything tracked by git except the
  # gemspec, built gems, bin/spec/CI/planning dirs, and dev-only config files.
  gemspec = File.basename(__FILE__)
  dev_files = %w[Gemfile Rakefile .rspec .rubocop.yml .ruby-version .yardopts .simplecov].freeze
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.end_with?('.gem') ||
        f.start_with?('bin/', 'spec/', '.git', '.github/', 'docs/') ||
        dev_files.include?(f)
    end
  end
  spec.require_paths = ['lib']

  spec.add_dependency 'activesupport', '>= 6.1'
  spec.add_dependency 'flipper', '>= 1.0'

  spec.add_development_dependency 'activerecord', '>= 6.1'
  spec.add_development_dependency 'mongoid', '>= 8.0'
  spec.add_development_dependency 'railties', '>= 6.1'
  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rbs', '~> 3.5'
  spec.add_development_dependency 'rspec', '~> 3.13'
  spec.add_development_dependency 'rubocop', '~> 1.88'
  spec.add_development_dependency 'rubocop-performance', '~> 1.26'
  spec.add_development_dependency 'rubocop-rake', '~> 0.7'
  spec.add_development_dependency 'rubocop-rspec', '~> 3.10'
  spec.add_development_dependency 'simplecov', '~> 0.22'
  spec.add_development_dependency 'sqlite3', '>= 1.4'
  spec.add_development_dependency 'yard', '~> 0.9'
end
