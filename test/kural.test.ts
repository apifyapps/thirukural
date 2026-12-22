import assert from 'node:assert/strict';
import { describe, it } from 'node:test';

import {
  FIRST_KURAL,
  LAST_KURAL,
  MOCK_API_URL,
  kuralUrl,
  nextKuralNumber,
  parseKural,
  previousKuralNumber,
  randomKuralNumber,
} from '../src/kural.ts';

describe('kuralUrl', () => {
  it('puts the kural number in the API URL', () => {
    assert.equal(kuralUrl(42), 'http://apify.heroku.com/api/thirukural/42.json');
  });
});

describe('randomKuralNumber', () => {
  it('stays between the first and last kural', () => {
    assert.equal(randomKuralNumber(() => 0), FIRST_KURAL);
    assert.equal(randomKuralNumber(() => 0.9999999), LAST_KURAL);
  });
});

describe('previousKuralNumber and nextKuralNumber', () => {
  it('moves one kural back and forward', () => {
    assert.equal(previousKuralNumber(10), 9);
    assert.equal(nextKuralNumber(10), 11);
  });

  it('stops at the first and last kural', () => {
    assert.equal(previousKuralNumber(FIRST_KURAL), null);
    assert.equal(nextKuralNumber(LAST_KURAL), null);
  });
});

describe('parseKural', () => {
  it('parses the JSON string the API returns', () => {
    assert.deepEqual(parseKural('{"id":1,"kural":"text"}'), { id: 1, kural: 'text' });
  });

  it('accepts an already parsed object', () => {
    assert.deepEqual(parseKural({ id: 2, kural: 'text' }), { id: 2, kural: 'text' });
  });

  it('rejects an unexpected payload', () => {
    assert.throws(() => parseKural('{"error":"not found"}'));
  });
});

describe('mock API', () => {
  it('builds the mock URL for a kural', () => {
    assert.equal(kuralUrl(7, MOCK_API_URL), '/mock/api/thirukural/7.json');
  });
});
