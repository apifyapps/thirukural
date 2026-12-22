# Thirukural

A small Sinatra app that shows a kural from the Thirukural, with Previous,
Next and Random buttons. Kurals are loaded in the browser from the APIfy
Thirukural API.

## Requirements

- Ruby 4.0 (see `.ruby-version`) and Bundler
- Node.js 22.18 or later (runs the TypeScript build script without a compile step)

## Run it

```sh
bundle install
npm install
npm run build        # compiles src/*.ts to public/javascripts and copies jQuery and Bootstrap to public/vendor
bundle exec rackup   # serves the app on http://localhost:9292
```

`public/javascripts/` and `public/vendor/` are build output and are not committed,
so run `npm run build` before starting the app and after changing anything in `src/`.

## Kural source

The page loads kurals in the browser from the URL in `KURAL_API_URL`, which
defaults to the original APIfy API (`http://apify.heroku.com/api/thirukural/:id.json`).
That API went offline with Heroku's free tier, so for now run the app against the
mock API, which answers in the same JSONP shape from `data/mock_kurals.json`:

```sh
KURAL_API_URL=/mock/api/thirukural/:id.json bundle exec rackup
```

Check whether a source still answers (exits with 1 when it is broken):

```sh
npm run check-source                                                      # the APIfy API
npm run check-source -- http://localhost:9292/mock/api/thirukural/:id.json # the mock
```

If kurals can't be loaded, the page now shows an error under the kural.

## Tests

```sh
bundle exec rake test   # Sinatra routes, page markup, the SCSS stylesheet and the mock API
npm test                # TypeScript helpers in src/kural.ts
npm run typecheck       # strict type check of the app, tests and build script
```

## Layout

- `app.rb`, `config.rb`, `helper.rb`, `config.ru`: the Sinatra app
- `mock_api.rb`, `data/mock_kurals.json`: mock of the APIfy thirukural API
- `views/`: Haml templates
- `public/stylesheets/sass/`: SCSS, compiled on request with Dart Sass (`sass-embedded`)
- `src/`: TypeScript for the page (`kural.ts` holds the logic, `app.ts` wires it to the page)
- `scripts/copy-vendor.ts`: copies browser libraries from `node_modules` into `public/vendor`
- `scripts/check-source.ts`: checks whether a kural source still answers
