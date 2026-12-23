require 'bundler/setup'
require 'sinatra/base'
require 'haml'
require 'sass-embedded'
require './config'
require './mock_api'
require './helper'

class RandomKural < Sinatra::Base
  use MockKuralApi

  get '/' do
    haml :index
  end

  # Replaces Sass::Plugin::Rack from the old Ruby Sass gem, which no longer
  # works. The SCSS is compiled with Dart Sass (sass-embedded) on request and
  # cached by Sinatra outside development.
  get '/stylesheets/:name.css' do
    template = params[:name]
    pass unless File.exist?(File.join(settings.stylesheets, "#{template}.scss"))

    content_type :css
    scss template.to_sym, views: settings.stylesheets
  end
end
