# ParkSpot #Here

ParkSpot is a Ruby on Rails SaaS app for the **Campus Transport Office**. Staff and students request parking permits and reserve visitor spots. The office approves requests and sees daily occupancy.

SENG 361 team project, Version B, Option 1.

## Team: Do-Spot

| Role | Member |
|---|---|
| Product Owner | Abdullah Almutairi |
| Scrum Master | Youssef Al-Anazi |
| Developer | Abdulaziz Altamimi |
| Developer | Abdulsalam Alruwaili |

Roles may rotate each sprint. If they do, update this table.

## Requirements

- Ruby 3.2 or newer (`ruby -v`)
- Rails 8 (`gem install rails`)
- SQLite 3
- Git and, for the team workflow, the GitHub CLI (`gh`)

## Setup

```bash
git clone https://github.com/Almutairi0/ParkSpot-SAAS.git
cd ParkSpot-SAAS
bin/setup          # installs gems, prepares the database, starts the server
```

To start the server again later:

```bash
bin/dev            # http://localhost:3000
```

`bin/setup` also loads the demo accounts and data below. Sign in at http://localhost:3000.

To reset the database and load the demo data:

```bash
bin/rails db:reset
```

## Tests

```bash
bin/rails test
bin/rails test:system   # browser tests, once they exist
```

The GitHub Actions workflow in `.github/workflows/ci.yml` runs the tests, RuboCop and Brakeman on every pull request.

## Demo accounts

Created by `db/seeds.rb` in development (`bin/setup` or `bin/rails db:seed`):

| Role | Email | Password | Try |
|---|---|---|---|
| Admin (Transport Office) | admin@uoh.edu.sa | parkspot-demo | Manage lots, approve or reject requests, daily occupancy |
| Staff | staff@uoh.edu.sa | parkspot-demo | Request a permit, reserve and cancel a visitor spot |
| Student | student@uoh.edu.sa | parkspot-demo | Request a permit, track its status |

The seeds also add two lots (North and South) with visitor spots, and one permit request in each status.

New sign-ups must use a `@uoh.edu.sa` email. Admin accounts can only be created in the seeds or the console.

### Emails

Decision emails (US-11) are not sent in development. Open http://localhost:3000/rails/mailers/permit_request_mailer/decision to see one. Production needs SMTP settings in `config/environments/production.rb`.

## Deployed app

Not deployed yet. Use the setup steps above to run it locally. When it is deployed, put the link here.

## How we work

Each user story is a GitHub issue. Each issue gets its own feature branch and a reviewed pull request. Nobody pushes to `master` directly. The full rules are in [CONTRIBUTING.md](CONTRIBUTING.md).
