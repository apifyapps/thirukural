ENV['APP_ENV'] = 'test'

require 'minitest/autorun'
require 'rack/test'
require_relative '../app'

class RandomKuralTest < Minitest::Test
  include Rack::Test::Methods

  def app
    RandomKural
  end

  def test_home_page_renders_the_kural_page
    get '/'

    assert last_response.ok?
    body = last_response.body
    assert_includes body, '<title>Thirukural</title>'
    assert_includes body, 'id="kural-content"'
    assert_includes body, 'id="random-kural"'
    assert_includes body, 'id="prev-kural"'
    assert_includes body, 'id="next-kural"'
    assert_includes body, 'src="/javascripts/app.js"'
  end

  def test_styles_are_compiled_from_scss
    get '/stylesheets/styles.css'

    assert last_response.ok?
    assert_match %r{text/css}, last_response.content_type
    assert_match(/#kural-content\s*\{\s*margin:\s*20px;?\s*\}/, last_response.body)
  end

  def test_unknown_stylesheet_is_not_found
    get '/stylesheets/missing.css'

    assert_equal 404, last_response.status
  end
end
