# Local setup notes

## Verify the environment

1. Run `psql -d postgres -c 'SHOW server_version;'` to check the running server. `psql --version` reports the client version.
2. Run `bundle check` to confirm that the locked gems are installed. If the `pg` gem fails to build, check that `pg_config` is on `PATH`. Postgres.app ships it in the versioned `bin` directory, for example `/Applications/Postgres.app/Contents/Versions/16/bin`.
3. Run `curl -fsS http://127.0.0.1:3000/` after Rails starts. The home page contains `Share a secret now...`.
4. Open [MailCatcher](http://127.0.0.1:1080/) when checking mail. The browser inbox uses port `1080`, and the app delivers over SMTP on `1025`.
5. Run `bundle exec rspec` against the fresh local test database. Confirm the test database before running the suite, since the specs truncate it.

## JavaScript specs

Run the full suite with Chrome and a matching ChromeDriver. Put the ChromeDriver
executable on `PATH` if Selenium cannot find it. The suite includes a
[backport of the Capybara session-reset fix](https://github.com/teamcapybara/capybara/pull/2868)
for Chrome 158 and later in [its shared driver setup](../spec/support/capybara.rb).
Recheck the suite without the backport when upgrading to a Capybara release that
includes the fix. Keep machine-specific driver paths in ignored files.

To run the rest of the suite while you set up Chrome, use `bundle exec rspec --tag '~js'`.
