# thirukural

Instructions for coding agents working in this repository. `CLAUDE.md` is a
symlink to this file, so edit `AGENTS.md`.

## Project

A small Sinatra app (Ruby 4.0, Haml, SCSS) that shows one kural from the
Thirukural with Previous, Next and Random buttons. The page loads kurals in the
browser from the URL in `KURAL_API_URL`. The original APIfy API on Heroku is
offline, so `mock_api.rb` serves the same JSONP shape from
`data/mock_kurals.json`. See `README.md` for the layout.

- `app.rb`, `config.rb`, `helper.rb`, `config.ru`: the Sinatra app
- `mock_api.rb`, `data/mock_kurals.json`: mock of the APIfy thirukural API
- `views/`: Haml templates; `public/stylesheets/sass/`: SCSS (Dart Sass)
- `src/`: TypeScript for the page (`kural.ts` logic, `app.ts` wiring)
- `scripts/`: TypeScript build and source-check scripts, run directly by Node

## Working here

```sh
bundle install && npm install
npm run build                                                  # TypeScript -> public/javascripts, vendored libs -> public/vendor
KURAL_API_URL=/mock/api/thirukural/:id.json bundle exec rackup # run against the mock API
bundle exec rake test                                          # Ruby tests
npm test && npm run typecheck                                  # TypeScript tests and strict type check
```

- Write browser code in TypeScript in `src/`; never edit `public/javascripts/`
  or `public/vendor/`, which are build output and not committed.
- Keep the mock API answering in the same shape as the original APIfy API.
- Run both test suites and the type check before you call a change done.

<!-- agentic-engineering:skills -->
## Agent skills

Skills live in `.agents/skills` (`.claude/skills` is a symlink to it). They are
listed in `.agents/skills.yml` and come from skills repos kept as git submodules
in `.agents/skills-repos`, each pinned to a commit.

- After cloning, run `.agents/install-skills.sh`.
- To add or drop a skill, edit `.agents/skills.yml` and run `.agents/install-skills.sh`.
- To move the skills repos to their latest commits, run `.agents/install-skills.sh --update`.
- `.agents/install-skills.sh --check` shows drift and skills that are available but not selected.
- Put a skill specific to this repo straight in `.agents/skills/<name>/SKILL.md`;
  the install script leaves skills it did not install alone.

Set up with `agentic-engineering-setup.sh` from
[sathish316/apify-commons](https://github.com/sathish316/apify-commons).
