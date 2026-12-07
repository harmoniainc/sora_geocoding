require 'date'

# Helpers for the version:* tasks.
module VersionTask
  ROOT = File.expand_path('..', __dir__)
  VERSION_FILE = File.join(ROOT, 'lib/sora_geocoding/version.rb')
  CHANGELOG_FILE = File.join(ROOT, 'CHANGELOG.md')
  LEVELS = %w[major minor patch].freeze

  module_function

  def current_version
    File.read(VERSION_FILE)[/VERSION = '(\d+\.\d+\.\d+)'/, 1] || abort('VERSION not found in version.rb')
  end

  def next_version(current, level)
    major, minor, patch = current.split('.').map(&:to_i)
    case level
    when 'major' then [major + 1, 0, 0]
    when 'minor' then [major, minor + 1, 0]
    when 'patch' then [major, minor, patch + 1]
    end.join('.')
  end

  def update_version_file(from, to)
    File.write(VERSION_FILE, File.read(VERSION_FILE).sub("VERSION = '#{from}'", "VERSION = '#{to}'"))
  end

  # Turns the "Unreleased" section into the new release.
  # If there is no "Unreleased" section, a release entry is added at the top.
  def update_changelog(version)
    heading = "#{version} (#{Date.today.strftime('%Y %b %-d')})"
    text = File.read(CHANGELOG_FILE)
    if text.match?(/^Unreleased$/)
      text = text.sub(/^Unreleased$/, heading)
    else
      entry = "#{heading}\n------------------\n- Bump version\n\n"
      text = text.sub(/\A(Changelog\n=+\n\n)/) { "#{Regexp.last_match(1)}#{entry}" }
    end
    File.write(CHANGELOG_FILE, text)
  end
end

namespace :version do
  desc 'Show the current version'
  task :show do
    puts VersionTask.current_version
  end

  desc 'Bump the version (major|minor|patch), update CHANGELOG.md and Gemfile.lock'
  task :bump, [:level] do |_task, args|
    level = args[:level] || 'patch'
    abort "level must be one of: #{VersionTask::LEVELS.join(', ')}" unless VersionTask::LEVELS.include?(level)

    from = VersionTask.current_version
    to = VersionTask.next_version(from, level)
    VersionTask.update_version_file(from, to)
    VersionTask.update_changelog(to)
    sh 'bundle lock --local'
    puts "#{from} -> #{to}"
  end
end
