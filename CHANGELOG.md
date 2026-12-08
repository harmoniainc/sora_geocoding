Changelog
=========

0.4.1 (2026 Dec 8)
------------------
- Bump version

0.4.0 (2026 Dec 8)
------------------
- fix: exclude merge commits from generated CHANGELOG entries
- test: build expected URL with URI.encode_www_form so names with apostrophes pass
- fix: update Gemfile.lock entry directly in version bump instead of running bundler
- fix: disable bundler deployment mode when regenerating Gemfile.lock in version bump
- build: pin prism below 2.0 so Ruby 3.0 CI can install (prism 2.x native gems need Ruby 3.3+)
- build: pin ffi below 1.17 so Linux CI works on Ruby 3.0 (RubyGems 3.2)
- docs: explain GitHub App secrets for version bump
- ci: use GitHub App token to open bump pull requests so CI runs
- docs: describe pull request based version bump and tagging
- ci: create version tag when the bump pull request is merged
- ci: open a pull request for version bump instead of pushing to main
- fix: push version tag explicitly as an annotated tag in bump workflow
- docs: describe automatic version bump in README
- ci: bump version automatically on push to main
- ci: run test and lint workflow on main branch
- feat: pick bump level from Conventional Commits and list changes in CHANGELOG
- ci: run RuboCop in CI
- refactor: simplify Request#protocol
- chore: disable Style/WordArray for XML fixture in spec
- style: remove redundant constant base in configuration spec
- style: remove redundant dir glob sort in spec_helper
- style: use string interpolation in Request
- style: use disable-next for Metrics/AbcSize in Request
- style: align multi-line string in Request
- refactor: use lookup table for HTTP error responses in Request
- refactor: merge duplicate ERROR and FATAL branches in Logger#add
- refactor: remove redundant flatten in Geohash#integrate_bits
- refactor: simplify respond_to_missing? in ConfigurationHash
- refactor: use endless range in Base#handle
- refactor: use safe navigation in SoraGeocoding.search
- refactor: use instance_of? when comparing classes in rmerge
- refactor: move version task helpers into VersionTask module
- chore: disable RuboCop cops that conflict with project design
- chore: update .rubocop.yml for RuboCop 1.x
- docs: document version bump in README
- ci: add workflow to bump version from GitHub Actions
- feat: add rake version:bump task
- docs: set 0.3.0 release date in CHANGELOG

0.3.0 (2026 Dec 8)
------------------
- Require Ruby 3.0 or later (Ruby 2.x is no longer supported).
- Add `rexml` and `logger` as runtime dependencies.
- Run CI on Ruby 3.0 to 3.4.

0.2.3 (2024 Mar 11)
------------------
- Bump yard from 0.9.25 to 0.9.36

0.2.2 (2020 Aug 15)
------------------
- Converting latitude and longitude to a string for use in Geohash initialization.

0.2.0 (2020 Aug 15)
------------------
- Added geohash method.

0.1.0 (2020 Aug 5)
------------------
First release.
