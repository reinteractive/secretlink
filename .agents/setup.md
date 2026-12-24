# Local setup notes

## Verify the environment

1. Run `psql -d postgres -c 'SHOW server_version;'` to check the running server. `psql --version` reports the client version.
2. Run `bundle check` to confirm that the locked gems are installed. If the `pg` gem fails to build, check that `pg_config` is on `PATH`. Postgres.app ships it in the versioned `bin` directory, for example `/Applications/Postgres.app/Contents/Versions/16/bin`.
3. Run `curl -fsS http://127.0.0.1:3000/` after Rails starts. The home page contains `Share a secret now...`.
4. Open [MailCatcher](http://127.0.0.1:1080/) when checking mail. The browser inbox uses port `1080`, and the app delivers over SMTP on `1025`.
5. Run `bundle exec rspec` against the fresh local test database. Confirm the test database before running the suite, since the specs truncate it.

## JavaScript specs

With Capybara 3.40.0 and Chrome 158 or later, browser teardown can fail with
`invalid argument: * is not a valid URL`. One failed reset can affect later
examples too.

The full suite was verified on Chrome 159 with a matching ChromeDriver and a
[backport of the upstream Capybara fix](https://github.com/teamcapybara/capybara/pull/2868)
loaded through local RSpec configuration. Keep machine-specific driver paths
in ignored files. Recheck the suite without the backport after upgrading to a
Capybara release that includes the fix.

To run the rest of the suite while you set up Chrome, use `bundle exec rspec --tag '~js'`.
