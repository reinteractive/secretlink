secretlink.org
==============================================

_An application that facilitates sharing secrets._

[![Test Coverage](https://codeclimate.com/repos/5848e0abc73d236cfb0008a6/badges/3092c9a55640812a1290/coverage.svg)](https://codeclimate.com/repos/5848e0abc73d236cfb0008a6/coverage)
[![Code Climate](https://codeclimate.com/repos/5848e0abc73d236cfb0008a6/badges/3092c9a55640812a1290/gpa.svg)](https://codeclimate.com/repos/5848e0abc73d236cfb0008a6/feed)

Sharing of passwords, keys, and files can be difficult to perform securely. This
application allows a secret to be shared and viewed via a unique url. After the
secret is viewed once, it is deleted.

secretlink.org is available for anyone to use at [https://secretlink.org/](https://secretlink.org/),
it is a Ruby on Rails application created and built by [reinteractive](https://reinteractive.com/)
and hosted through reinteractive's [OpsCare service](https://reinteractive.com/service/ops-care).
It has been made open source to ensure transparency on the service and to encourage contribution
to improve the security of the application.

All pull requests welcome.

If you do not want to (or can not) use our hosted version, you are welcome to run
your own version for your own company or organisation, we only stipulate that you
may not run it as a service for third parties in competition to https://secretlink.org/


The typlical workflow:
---------------------------

- Someone visits [https://secretlink.org/](https://secretlink.org/) and enters their email
  address and the recipient's email address. The recipient's email address isn't strictly necessary at this point but it reduces confusion for non-technical users.
- An email link with a one-time authentication token is sent to the email.
- They follow the link to a form where they can enter the secret info that they want
  to share. The recipient's email address will automatically be filled in if it was provided when creating the auth token.
- The secret is encrypted with a one time key, the encrypted secret is stored on the
  server without the key.
- A link to decrypt the secret is sent to the recipient's email address including the
  one time decryption key which is not stored on server.
- The recipient views the secret and the encrypted version is deleted from the
  database.
- A note is emailed to the sender saying the secret has been read.


## Tech stack and required services

- Ruby 3.2.2, Rails 8.0.1, and Bundler 2.5.16. See [.ruby-version](.ruby-version) and [Gemfile.lock](Gemfile.lock).
- PostgreSQL with a local role that can create the development and test databases. Local setup was verified with PostgreSQL 16.12 from Postgres.app.
- MailCatcher for local email delivery. Rails sends development email to `localhost:1025`.
- Chrome and a matching ChromeDriver for JavaScript specs.

## Development setup

1. Start PostgreSQL. Check the running server version with `psql -d postgres -c 'SHOW server_version;'`.
2. Create the local configuration files if they are missing.

	```bash
	test -f .env || cp .env.example .env
	test -f config/database.yml || cp config/database.example.yml config/database.yml
	```

	Edit `config/database.yml` if PostgreSQL uses a custom host, port, or role.

3. Install the gems, prepare both databases, and start Rails.

	```bash
	gem install bundler -v 2.5.16
	bundle install
	bin/rails db:prepare
	bin/dev -b 127.0.0.1
	```

4. Open [the development app](http://localhost:3000/).

`bin/setup` also installs dependencies, prepares the databases, clears Rails
logs and temporary files, and starts the server. Pass `--skip-server` to omit
startup. Use the commands above to keep existing logs and temporary files.

### Third-party integrations for local development

- Set `RECAPTCHA_SITE_KEY` and `RECAPTCHA_SECRET_KEY` in `.env` for the manual email request form. Use an invisible reCAPTCHA v2 key pair registered for `localhost`. [reCAPTCHA admin console](https://www.google.com/recaptcha/admin)
- Set `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` in `.env` to test Google sign-in manually. Register `http://localhost:3000/auth/google_oauth2/callback` as a redirect URI when using the sample settings.
- Install and start MailCatcher in a separate terminal to capture development email.

	```bash
	gem install mailcatcher
	mailcatcher --ip 127.0.0.1 --foreground
	```

	Open [the MailCatcher inbox](http://127.0.0.1:1080/).

Rails boots and the specs run with the credential placeholders in `.env.example`.


Configuration
----------------------------------------------

Configuration options are stored in config/initializers/topsekrit.rb, and can
be used to:

- Restrict creation of secrets to email addresses from certain domains.
- Restrict sharing of secrets to email addresses from certain domains.
- Set a maximum expiry time for secrets.
- Set the Google OAuth2 configuration.


Walkthrough / Smoke Test
----------------------------------------------

Once running, with mailcatcher on your local box, you should be able to send a
secret to yourself.

- Go to http://127.0.0.1:3000/ and enter an email address.
- Follow the link emailed to you (which you will see in the mailcatcher
  browser on http://127.0.0.1:1080,
- Enter a secret and recipient details and send it
- Follow the link emailed to the second email address (which you will see
  in the mailcatcher browser on http://127.0.0.1:1080
- View the secret
- See the confirmation email that the secret has been read in the mailcatcher
  browser


## Test suite

Run the suite from the repository root after preparing the test database.

```bash
bundle exec rspec
```

The specs truncate the test database. Use a dedicated local `topsekrit_test` database.

### Known setup issues

Capybara 3.40.0 can fail to reset browser sessions on Chrome 158 and later.
See the [local setup notes](.agents/setup.md#javascript-specs) for the upstream fix
and the command to run the specs that do not need Chrome.


Staging Environment
----------------------------------------------

The staging environment is hosted on Heroku.

Access it at [staging.secretlink.org](https://satging.secretlink.org/)

To deploy to staging, push the master branch to heroku git repository:

    First get invite to repo from Ops Staff
    git remote add staging https://git.heroku.com/rei-secretlink-staging.git
    git push staging develop:master

To test sending emails, you must validate any recepient emails first,
using the sandbox domain in the mailgun control panel on the Heroku Dasboard.

Production Environment
----------------------------------------------

The production environment is hosted on Heroku.

Access it at [secretlink.org](https://secretlink.org/)

To deploy to production, push the master branch to heroku git repository:

    First get invite to repo from Ops Staff
    git remote add production https://git.heroku.com/rei-secretlink-production.git
    git push production master:master

These should automatic run, but if they didnt and are needed then:

    heroku run rake assets:precompile -a rei-secretlink-production
    heroku run rake db:migrate -a rei-secretlink-production

Some helpful commands:

    heroku restart -a rei-secretlink-production
    heroku logs --tail -a rei-secretlink-production

