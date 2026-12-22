// Pure helpers for picking and loading a kural. Kept free of DOM and jQuery
// so they can be unit tested with Node.

export const FIRST_KURAL = 1;
export const LAST_KURAL = 1330;

// JSONP endpoint served by APIfy. jQuery adds the callback parameter.
export const API_URL = 'http://apify.heroku.com/api/thirukural/:id.json';

export interface Kural {
  id: number | string;
  kural: string;
}

// Mock endpoint served by this app (mock_api.rb) in the same JSONP shape.
export const MOCK_API_URL = '/mock/api/thirukural/:id.json';

export function kuralUrl(number: number, apiUrl: string = API_URL): string {
  return apiUrl.replace(':id', String(number));
}

export function randomKuralNumber(random: () => number = Math.random): number {
  return Math.floor(random() * LAST_KURAL) + 1;
}

// Returns null when there is no previous kural, so the caller does nothing.
export function previousKuralNumber(number: number): number | null {
  return number !== FIRST_KURAL ? number - 1 : null;
}

// Returns null when there is no next kural, so the caller does nothing.
export function nextKuralNumber(number: number): number | null {
  return number !== LAST_KURAL ? number + 1 : null;
}

// The API answers with a JSON string wrapped in the JSONP callback, so the
// payload is parsed again here. An already parsed object is accepted too.
export function parseKural(payload: unknown): Kural {
  const data: unknown = typeof payload === 'string' ? JSON.parse(payload) : payload;
  if (typeof data !== 'object' || data === null || !('kural' in data) || !('id' in data)) {
    throw new Error('Unexpected kural payload');
  }
  return data as Kural;
}
