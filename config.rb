require 'sinatra/base'

class RandomKural < Sinatra::Base
  configure do
    enable :sessions
  end

  set :root, File.dirname(__FILE__)
  set :stylesheets, File.join(root, 'public', 'stylesheets', 'sass')

  # Where the page loads kurals from. Defaults to the original APIfy API.
  # Set KURAL_API_URL=/mock/api/thirukural/:id.json to use the mock data.
  set :kural_api_url, ENV.fetch('KURAL_API_URL', 'http://apify.heroku.com/api/thirukural/:id.json')
end
