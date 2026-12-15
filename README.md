# WAS Registrar App

[![CircleCI](https://circleci.com/gh/sul-dlss/was-registrar-app/tree/main.svg?style=svg)](https://circleci.com/gh/sul-dlss/was-registrar-app/tree/main)
[![codecov](https://codecov.io/gh/sul-dlss/was-registrar-app/graph/badge.svg?token=xa5nf8ztic)](https://codecov.io/gh/sul-dlss/was-registrar-app)

The WAS Registrar App (WRA) is a Rails application that:
* Allows a web archivist to update configuration and schedule web archive collections to be fetched.
* Allows a web archivist to monitor fetch workflow outcomes.
* Initiates web archive fetch workflows according to schedule.
* Maintains state for web archive collections.

WAS Registrar App is the successor to the [Web Registrar](https://github.com/sul-dlss/was-registrar).

## Requirements
* Ruby 4.0.7
* Node and yarn for building assets
* Docker / Docker Compose (for Postgres)
* tmux (required by [overmind](https://github.com/DarthSim/overmind), which `bin/dev` uses)

## Running locally
```
docker compose up -d
bin/setup
```

`bin/setup` installs gems and JS packages, prepares the databases (including the Solid Queue database), and starts the app with `bin/dev`. Afterwards, `docker compose up -d` and `bin/dev` are enough.

`bin/dev` starts the Rails server, css/js bundling, and the Solid Queue workers. The app will be available on [http://localhost:3000](http://localhost:3000).

To run several checkouts at once (e.g., git worktrees), give each its own port: `PORT=3001 bin/dev`.

## Tests
```
bin/rails test:prepare
bin/rubocop
bin/rspec
```

## Background processing
Background processing is performed by [Solid Queue](https://github.com/rails/solid_queue), using a separate `queue` database. Workers are configured in `config/queue.yml`: a single worker processes one job at a time (to avoid slamming WASAPI providers) and also runs recurring tasks from `config/recurring.yml`.

Jobs can be monitored from [/jobs](http://localhost:3000/jobs) (Mission Control).

The workers are started locally by `bin/dev` (or run `bin/jobs`).

In deployed environments, the workers run as the `solid_queue` systemd service, which is stopped and started by Capistrano. Database connection settings are provided by environment variables (`DATABASE_USERNAME`, `DATABASE_PASSWORD`, `DATABASE_HOSTNAME`, `DATABASE_PORT`, `DATABASE_NAME`, `DATABASE_QUEUE_NAME`), which puppet sets.

## Deploying
To deploy to [stage](https://was-registrar-app-stage.stanford.edu): `bundle exec cap stage deploy`

To deploy to [production](https://was-registrar-app.stanford.edu): `bundle exec cap prod deploy`

## Auditing
To audit the WARCs that have been accessioned in SDR against the WARCs available from a WASAPI provider,
use an audit rake task.

For a collection that is configured in WRA: 

```
bin/rake audit_collection['<collection druid>']
```

This will return a list of WARC filenames that are available but have not been accessioned. This will respect embargoes and exclude WARCs from the current month.

For example:
```
RAILS_ENV=production bin/rake audit_collection['druid:hw105qf0103']
```

For a collection that is not configured in WRA: 
```
bin/rake audit['<collection_druid>','<wasapi_collection_id>','<wasapi_account>','<embargo_months>']
```


For example:
```
RAILS_ENV=production bin/rake audit['druid:gq319xk9269','14373','shl','1']
```

This will return a list of WARC filenames that are available but have not been accessioned. This will respect the embargo parameter and exclude WARCs from the current month.



## Remediating
To fetch and initiate a one-time registration for missing WARCs (based on the auditing procedure described above),
use a remediate rake task:
* For a collection that is configured in WRA: `bin/rake remediate_collection['<collection druid>']`
* For a collection that is not configured in WRA: `bin/rake remediate['<collection_druid>','<wasapi_collection_id>','<wasapi_account>','<embargo_months>']`

For example:
```
RAILS_ENV=production bin/rake remediate_collection['druid:hw105qf0103']`
RAILS_ENV=production bin/rake remediate['druid:gq319xk9269','14373','shl','1']
```

## Reset Process (for QA/Stage)

### Requirements


### Steps

1. Pause the queues: https://was-registrar-app-stage.stanford.edu/jobs/
2. [Reset the database](https://github.com/sul-dlss/DeveloperPlaybook/blob/main/best-practices/db_reset.md) including seeding.
3. Verify the default collection has been created and no jobs are reported
4. Run the `web_archive_accessioning_spec` (`bundle exec rspec spec/features/web_archiving_accessioning_spec.rb`) integration test and verify that a `One-time WARC` is created.
5. Verify that `https://library.stanford.edu/sites/all/themes/sulair2016/logo.svg` is indexed: https://swap-stage.stanford.edu/was/*/https://library.stanford.edu/sites/all/themes/sulair2016/logo.svg
