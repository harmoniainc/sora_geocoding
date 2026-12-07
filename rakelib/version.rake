require 'date'

namespace :version do
  ROOT = File.expand_path('..', __dir__)
  VERSION_FILE = File.join(ROOT, 'lib/sora_geocoding/version.rb')
  CHANGELOG_FILE = File.join(ROOT, 'CHANGELOG.md')
  LEVELS = %w[major minor patch].freeze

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
    text = if text.match?(/^Unreleased$/)
             text.sub(/^Unreleased$/, heading)
           else
             text.sub(/\A(Changelog\n=+\n\n)/) { "#{Regexp.last_match(1)}#{heading}\n------------------\n- Bump version\n\n" }
           end
    File.write(CHANGELOG_FILE, text)
  end

  desc 'Show the current version'
  task :show do
    puts current_version
  end

  desc 'Bump the version (major|minor|patch), update CHANGELOG.md and Gemfile.lock'
  task :bump, [:level] do |_task, args|
    level = args[:level] || 'patch'
    abort "level must be one of: #{LEVELS.join(', ')}" unless LEVELS.include?(level)

    from = current_version
    to = next_version(from, level)
    update_version_file(from, to)
    update_changelog(to)
    sh 'bundle lock --local'
    puts "#{from} -> #{to}"
  end
end
