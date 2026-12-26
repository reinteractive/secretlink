# SecretLink agent guidance

## Local setup

- Use the [README](README.md#development-setup) for setup commands and the [setup notes](.agents/setup.md) for verification and troubleshooting.
- Keep setup work local. Use the development and test databases, and capture mail in MailCatcher.
- Treat `.env`, `config/database.yml`, and machine-specific overrides as local configuration. Keep credentials out of shared files and tool output.
- Check which database the specs will use before running them. The suite truncates the test database.
- To preserve existing logs and temporary files, run the install and database commands in the README separately.
- Record the checks you ran and report failures and pending examples separately.
