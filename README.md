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

## Tests

```sh
bundle exec rake test   # Sinatra routes, page markup and the SCSS stylesheet
npm test                # TypeScript helpers in src/kural.ts
npm run typecheck       # strict type check of the app, tests and build script
```

## Layout

- `app.rb`, `config.rb`, `helper.rb`, `config.ru`: the Sinatra app
- `views/`: Haml templates
- `public/stylesheets/sass/`: SCSS, compiled on request with Dart Sass (`sass-embedded`)
- `src/`: TypeScript for the page (`kural.ts` holds the logic, `app.ts` wires it to the page)
- `scripts/copy-vendor.ts`: copies browser libraries from `node_modules` into `public/vendor`
