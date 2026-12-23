ENV['APP_ENV'] = 'test'

require 'json'
require 'minitest/autorun'
require 'rack/test'
require_relative '../app'

class MockKuralApiTest < Minitest::Test
  include Rack::Test::Methods

  def app
    RandomKural
  end

  def test_jsonp_answer_matches_the_apify_shape
    get '/mock/api/thirukural/1.json', callback: 'cb'

    assert last_response.ok?
    assert_match %r{javascript}, last_response.content_type
    match = /\Acb\((.*)\)\z/m.match(last_response.body)
    refute_nil match, 'expected a JSONP call'
    # APIfy sends the record as a JSON string inside the callback.
    record = JSON.parse(JSON.parse(match[1]))
    assert_equal 1, record['id']
    assert_includes record['kural'], 'அகர முதல'
  end

  def test_plain_json_without_a_callback
    get '/mock/api/thirukural/1330.json'

    assert last_response.ok?
    assert_equal 1330, JSON.parse(last_response.body)['id']
  end

  def test_kurals_without_mock_text_get_a_placeholder
    get '/mock/api/thirukural/500.json'

    assert_equal({ 'id' => 500, 'kural' => 'Mock kural 500' }, JSON.parse(last_response.body))
  end

  def test_numbers_outside_the_thirukural_are_not_found
    get '/mock/api/thirukural/0.json'
    assert_equal 404, last_response.status

    get '/mock/api/thirukural/1331.json'
    assert_equal 404, last_response.status
  end

  def test_unsafe_callback_names_are_rejected
    get '/mock/api/thirukural/1.json', callback: 'alert(1)//'

    assert_equal 400, last_response.status
  end

  def test_page_points_at_the_configured_kural_source
    get '/'

    assert_includes last_response.body,
                    '<meta content="http://apify.heroku.com/api/thirukural/:id.json" name="kural-api-url">'
  end
end
