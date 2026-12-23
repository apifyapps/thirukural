// Checks whether the kural source the page uses still answers, in the JSONP
// shape the page expects. Exits with 1 when the source is broken.
//
//   npm run check-source                                  # the APIfy API
//   npm run check-source -- http://localhost:9292/mock/api/thirukural/:id.json
import { API_URL, kuralUrl, parseKural } from '../src/kural.ts';

const apiUrl = process.argv[2] ?? process.env.KURAL_API_URL ?? API_URL;
const url = `${kuralUrl(1, apiUrl)}?callback=check`;

async function check(): Promise<string> {
  const response = await fetch(url, { signal: AbortSignal.timeout(15000) });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status}`);
  }
  const body = (await response.text()).trim();
  const match = /^check\((.*)\);?$/s.exec(body);
  if (!match) {
    throw new Error('the answer is not JSONP');
  }
  const kural = parseKural(JSON.parse(match[1]) as string);
  if (kural?.id === undefined || kural.kural === undefined) {
    throw new Error('the answer has no kural');
  }
  return `kural ${kural.id}: ${kural.kural}`;
}

try {
  console.log(`OK ${url}\n${await check()}`);
} catch (error) {
  const reason = error instanceof Error ? error.message : String(error);
  console.error(`BROKEN ${url}\n${reason}`);
  process.exitCode = 1;
}
