require 'json'
require 'sinatra/base'

# A stand-in for the APIfy thirukural API (apify.heroku.com), which went
# offline with Heroku's free tier. It answers in the same shape: the record is
# JSON-encoded, and with a callback the JSON string is wrapped in JSONP, which
# is why the page parses the payload a second time.
class MockKuralApi < Sinatra::Base
  FIRST_KURAL = 1
  LAST_KURAL = 1330
  DATA_FILE = File.expand_path('data/mock_kurals.json', __dir__)
  CALLBACK_PATTERN = /\A[A-Za-z_$][\w$.]*\z/

  def self.kurals
    @kurals ||= JSON.parse(File.read(DATA_FILE))
                    .fetch('kurals')
                    .to_h { |kural| [kural.fetch('id'), kural] }
  end

  get '/mock/api/thirukural/:id.json' do
    id = Integer(params[:id], exception: false)
    halt 404 unless id && id.between?(FIRST_KURAL, LAST_KURAL)

    record = self.class.kurals.fetch(id) { { 'id' => id, 'kural' => "Mock kural #{id}" } }
    body = record.to_json

    callback = params[:callback]
    if callback
      halt 400 unless callback.match?(CALLBACK_PATTERN)
      content_type :js
      "#{callback}(#{body.to_json})"
    else
      content_type :json
      body
    end
  end
end
