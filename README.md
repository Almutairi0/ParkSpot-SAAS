# ParkSpot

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

Filled in under US-12 (Deploy and document). Each role needs one account:

| Role | Email | Password |
|---|---|---|
| Admin (Transport Office) | _TBD_ | _TBD_ |
| Staff | _TBD_ | _TBD_ |
| Student | _TBD_ | _TBD_ |

## Deployed app

_Link added under US-12._

## How we work

Each user story is a GitHub issue. Each issue gets its own feature branch and a reviewed pull request. Nobody pushes to `master` directly. The full rules are in [CONTRIBUTING.md](CONTRIBUTING.md).
