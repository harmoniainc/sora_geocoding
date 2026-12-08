require 'date'
require 'open3'

# Helpers for the version:* tasks.
module VersionTask
  ROOT = File.expand_path('..', __dir__)
  VERSION_PATH = 'lib/sora_geocoding/version.rb'.freeze
  VERSION_FILE = File.join(ROOT, VERSION_PATH)
  CHANGELOG_FILE = File.join(ROOT, 'CHANGELOG.md')
  LOCKFILE = File.join(ROOT, 'Gemfile.lock')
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

  # Full commit messages (subject and body) since the last commit that touched version.rb.
  # That commit is the last release, so it works without tags.
  def release_messages
    base, = Open3.capture2('git', 'log', '-1', '--format=%H', '--', VERSION_PATH, chdir: ROOT)
    range = base.strip.empty? ? [] : ["#{base.strip}..HEAD"]
    out, = Open3.capture2('git', 'log', '--no-merges', '--format=%B%x00', *range, chdir: ROOT)
    out.split("\0").map(&:strip).reject(&:empty?)
  end

  def subjects(messages)
    messages.map { |message| message.lines.first.strip }
  end

  # Conventional Commits: `type!:` or BREAKING CHANGE -> major, feat -> minor, anything else -> patch.
  def auto_level(messages = release_messages)
    return 'none' if messages.empty?
    return 'major' if messages.any? { |m| m.match?(/^\w+(\([^)]*\))?!:|^BREAKING[ -]CHANGE:/) }
    return 'minor' if messages.any? { |m| m.match?(/^feat(\([^)]*\))?:/) }

    'patch'
  end

  def update_version_file(from, to)
    File.write(VERSION_FILE, File.read(VERSION_FILE).sub("VERSION = '#{from}'", "VERSION = '#{to}'"))
  end

  # Only the gem's own entry in Gemfile.lock changes on a bump. Edit it directly instead of
  # running `bundle lock`, which refuses to run when BUNDLE_DEPLOYMENT=true (set by CI).
  def update_lockfile(from, to)
    text = File.read(LOCKFILE)
    updated = text.sub(/^    sora_geocoding \(#{Regexp.escape(from)}\)$/, "    sora_geocoding (#{to})")
    abort 'sora_geocoding entry not found in Gemfile.lock' if updated == text
    File.write(LOCKFILE, updated)
  end

  # Turns the "Unreleased" section into the new release.
  # Without one, a release entry listing the commit subjects is added at the top.
  def update_changelog(version, entries)
    heading = "#{version} (#{Date.today.strftime('%Y %b %-d')})"
    text = File.read(CHANGELOG_FILE)
    if text.match?(/^Unreleased$/)
      text = text.sub(/^Unreleased$/, heading)
    else
      body = entries.empty? ? '- Bump version' : entries.map { |e| "- #{e}" }.join("\n")
      entry = "#{heading}\n#{'-' * heading.length}\n#{body}\n\n"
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

  desc 'Print the bump level implied by Conventional Commits since the last release (major|minor|patch|none)'
  task :auto_level do
    puts VersionTask.auto_level
  end

  desc 'Bump the version (major|minor|patch|auto), update CHANGELOG.md and Gemfile.lock'
  task :bump, [:level] do |_task, args|
    level = args[:level] || 'patch'
    level = VersionTask.auto_level if level == 'auto'
    if level == 'none'
      puts 'No releasable commits since the last version; nothing to do.'
      next
    end
    abort "level must be one of: auto, #{VersionTask::LEVELS.join(', ')}" unless VersionTask::LEVELS.include?(level)

    messages = VersionTask.release_messages
    from = VersionTask.current_version
    to = VersionTask.next_version(from, level)
    VersionTask.update_version_file(from, to)
    VersionTask.update_changelog(to, VersionTask.subjects(messages))
    VersionTask.update_lockfile(from, to)
    puts "#{from} -> #{to}"
  end
end
