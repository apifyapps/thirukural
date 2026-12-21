import {
  FIRST_KURAL,
  kuralUrl,
  nextKuralNumber,
  parseKural,
  previousKuralNumber,
  randomKuralNumber,
} from './kural.ts';

let number = FIRST_KURAL;

// Fetch Kural and Display
function fetchAndDisplayKural(): void {
  // jQuery 4 no longer turns a JSON request with "callback=?" into JSONP,
  // so JSONP is asked for explicitly.
  $.ajax({ url: kuralUrl(number), dataType: 'jsonp' }).done((payload: unknown) => {
    const data = parseKural(payload);
    $('#kural-number').html(String(data.id));
    $('#kural-content').html(data.kural);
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
