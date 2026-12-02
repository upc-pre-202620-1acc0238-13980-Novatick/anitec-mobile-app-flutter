// Converts the ANITEC Android string resources (ES default + EN overlay) to ARB.
// Usage: node tool/convert_strings.mjs <resDir> <outDir>
import { readdirSync, readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';

const [, , resDir, outDir] = process.argv;
mkdirSync(outDir, { recursive: true });

function unescapeAndroid(value) {
  return value
    .replace(/\\u([0-9a-fA-F]{4})/g, (_, hex) => String.fromCharCode(parseInt(hex, 16)))
    .replace(/\\n/g, '\n')
    .replace(/\\t/g, '\t')
    .replace(/\\'/g, "'")
    .replace(/\\"/g, '"')
    .replace(/\\\\/g, '\\')
    .replace(/\\@/g, '@')
    .replace(/\\\?/g, '?');
}

function readFile(file) {
  const xml = readFileSync(file, 'utf8');
  const out = new Map();
  const stringRe = /<string name="([^"]+)">([\s\S]*?)<\/string>/g;
  let m;
  while ((m = stringRe.exec(xml)) !== null) out.set(m[1], unescapeAndroid(m[2]));
  const pluralRe = /<plurals name="([^"]+)">([\s\S]*?)<\/plurals>/g;
  while ((m = pluralRe.exec(xml)) !== null) {
    const name = m[1];
    const items = new Map();
    const itemRe = /<item quantity="([^"]+)">([\s\S]*?)<\/item>/g;
    let i;
    while ((i = itemRe.exec(m[2])) !== null) items.set(i[1], unescapeAndroid(i[2]));
    out.set(name, { __plural: items });
  }
  return out;
}

function loadLocale(dir) {
  const map = new Map();
  if (!readdirSync) return map;
  for (const file of readdirSync(dir).sort()) {
    if (!file.endsWith('.xml')) continue;
    for (const [k, v] of readFile(join(dir, file))) map.set(k, v);
  }
  return map;
}

function toIcu(text, placeholders) {
  return text.replace(/%(\d+)\$([sd])/g, (_, n, t) => {
    placeholders.set(`p${n}`, t === 'd' ? 'int' : 'String');
    return `{p${n}}`;
  });
}

function buildArb(map) {
  const arb = { '@@locale': null };
  const messages = [...map.entries()];
  for (const [key, value] of messages) {
    if (value && typeof value === 'object' && value.__plural) {
      const placeholders = new Map();
      const branches = [];
      for (const [quantity, text] of value.__plural) {
        branches.push(`${quantity}{${toIcu(text, placeholders)}}`);
      }
      const countName = [...placeholders.keys()][0] ?? 'p1';
      const meta = { placeholders: {} };
      for (const [name, type] of placeholders) {
        meta.placeholders[name] = { type };
        if (type === 'int') meta.placeholders[name].format = 'decimalPattern';
      }
      arb[key] = `{${countName}, plural, ${branches.join(' ')}}`;
      arb[`@${key}`] = meta;
    } else {
      const placeholders = new Map();
      const text = toIcu(value, placeholders);
      arb[key] = text;
      if (placeholders.size > 0) {
        const meta = { placeholders: {} };
        for (const [name, type] of placeholders) meta.placeholders[name] = { type };
        arb[`@${key}`] = meta;
      }
    }
  }
  return arb;
}

const es = loadLocale(join(resDir, 'values'));
const en = loadLocale(join(resDir, 'values-en'));

for (const key of en.keys()) if (!es.has(key)) es.set(key, en.get(key));
for (const key of es.keys()) if (!en.has(key)) en.set(key, es.get(key));

// The lab-only alpha strings belong to the excluded labAlpha variant.
for (const key of [...es.keys()]) {
  if (key.startsWith('alpha_')) {
    es.delete(key);
    en.delete(key);
  }
}
// app_name lives in the manifest and the splash brand block, not in ARB.
es.delete('app_name');
en.delete('app_name');

const esArb = buildArb(es);
const enArb = buildArb(en);
esArb['@@locale'] = 'es';
enArb['@@locale'] = 'en';

writeFileSync(join(outDir, 'app_es.arb'), JSON.stringify(esArb, null, 2) + '\n');
writeFileSync(join(outDir, 'app_en.arb'), JSON.stringify(enArb, null, 2) + '\n');
console.log(`wrote ${Object.keys(esArb).length - 1} ES entries and ${Object.keys(enArb).length - 1} EN entries`);
