import {
  API_URL,
  FIRST_KURAL,
  kuralUrl,
  nextKuralNumber,
  parseKural,
  previousKuralNumber,
  randomKuralNumber,
} from './kural.ts';

let number = FIRST_KURAL;

// The server can point the page at another source, such as the mock API.
const apiUrl = $('meta[name="kural-api-url"]').attr('content') || API_URL;

// Fetch Kural and Display
function fetchAndDisplayKural(): void {
  // jQuery 4 no longer turns a JSON request with "callback=?" into JSONP,
  // so JSONP is asked for explicitly. A timeout makes a source that is gone
  // show up as an error instead of a page that never fills in.
  $.ajax({ url: kuralUrl(number, apiUrl), dataType: 'jsonp', timeout: 10000 })
    .done((payload: unknown) => {
      const data = parseKural(payload);
      $('#kural-error').prop('hidden', true).text('');
      $('#kural-number').html(String(data.id));
      $('#kural-content').html(data.kural);
    })
    .fail(() => {
      $('#kural-error')
        .prop('hidden', false)
        .text(`Could not load kural ${number}: the kural source is not responding.`);
    });
}

$(() => {
  $('#random-kural').on('click', () => {
    number = randomKuralNumber();
    fetchAndDisplayKural();
  });

  $('#prev-kural').on('click', () => {
    const previous = previousKuralNumber(number);
    if (previous !== null) {
      number = previous;
      fetchAndDisplayKural();
    }
  });

  $('#next-kural').on('click', () => {
    const next = nextKuralNumber(number);
    if (next !== null) {
      number = next;
      fetchAndDisplayKural();
    }
  });

  fetchAndDisplayKural();
});
