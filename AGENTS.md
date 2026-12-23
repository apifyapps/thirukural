# thirukural

A small Sinatra app that shows a kural from the Thirukural, with Previous,
Next and Random buttons. The page loads kurals in the browser (jQuery JSONP)
from `KURAL_API_URL`. The original APIfy API at apify.heroku.com is gone, so
use the built-in mock API (`mock_api.rb`, `data/mock_kurals.json`) when running
or testing. One of the APIfy apps (github.com/apifyapps).

## Commands

```sh
bundle install && npm install
npm run build                                              # src/*.ts -> public/javascripts, vendor libs -> public/vendor
KURAL_API_URL=/mock/api/thirukural/:id.json bundle exec rackup   # http://localhost:9292
bundle exec rake test                                      # Sinatra routes, markup, SCSS, mock API
npm test && npm run typecheck                              # TypeScript helpers and strict type check
npm run check-source                                       # does the APIfy kural source still answer?
```

Run all three test commands before calling a change done.

## Layout

- `app.rb`, `config.rb`, `helper.rb`, `config.ru`: the Sinatra app (Ruby 4.0, Sinatra 4, Haml 7)
- `mock_api.rb`, `data/mock_kurals.json`: mock of the APIfy thirukural API, same JSONP shape
- `views/`: Haml templates. Haml escapes `= yield`, so the layout uses `!= yield`.
- `public/stylesheets/sass/`: SCSS, compiled on request with Dart Sass (`sass-embedded`)
- `src/`: TypeScript for the page. Keep logic in `kural.ts` (tested with `node:test`) and DOM wiring in `app.ts`.
- `scripts/`: Node scripts run with type stripping (no compile step)

## Conventions

- `public/javascripts/` and `public/vendor/` are build output: never commit them, change `src/` or `scripts/copy-vendor.ts` instead.
- Front-end libraries come from npm (jQuery 4, Bootstrap 5, bootstrap-icons) and are copied by the build, not loaded from a CDN.
- Keep the mock API's responses in the same shape as the APIfy API so the app works against either.

<!-- agentic-engineering:skills:start (managed by apify-commons/agentic-engineering-setup.sh) -->
## Agent skills

Skills live in `.agents/skills`, and `.claude/skills` is a symlink to it.
`.agents/skills.yaml` lists them: the pstack skills (start with `poteto-mode`,
which picks the right workflow for a task), the `pdlc-*` product development
skills, and `ponytail-review` for reviewing a change before a PR.

The skills come from git repos pinned as submodules in `.agents/skills-repos`,
which `git clone --recurse-submodules` leaves out. After cloning, and after editing `.agents/skills.yaml`, run
`.agents/install-skills.sh`. Don't edit files under `.agents/skills-repos`:
change a source's `ref` in `.agents/skills.yaml` instead. A skill made for this
repo alone goes in `.agents/skills/<name>/SKILL.md` as a normal folder.
Skills that need per-repo settings (the `pdlc-*` skills) keep them under
`config:` in `.agents/skills.yaml`, which is committed.
<!-- agentic-engineering:skills:end -->
