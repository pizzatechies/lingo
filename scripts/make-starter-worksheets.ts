/**
 * Writes a short starter worksheet (CSV) per language that has no lessons yet: the ~35 words and phrases that make
 * the first five lessons (greetings, numbers 1-5, numbers 6-10, family, body). A native speaker fills in the
 * "translation" column; importing it in the course builder (or saving it as src/content/community/<id>.json via
 * scripts/import-worksheet.ts) turns it into five playable lessons.
 * Usage: npx tsx scripts/make-starter-worksheets.ts <output-folder>
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
import sw from '../src/content/courses/sw';
import { sourceItems } from '../src/content/community';
import { communityLanguages } from '../src/content/languages';
import { toCsv } from '../src/lib/csv';
import { WORKSHEET_HEADER } from '../src/lib/worksheet';

const STARTER = new Set([
  'sw.w.jambo', 'sw.w.nzuri', 'sw.w.asante', 'sw.s.habari-yako', 'sw.s.asante-sana', 'sw.s.nzuri-sana',
  'sw.w.moja', 'sw.w.mbili', 'sw.w.tatu', 'sw.w.nne', 'sw.w.tano', 'sw.s.moja-mbili-tatu',
  'sw.w.sita', 'sw.w.saba', 'sw.w.nane', 'sw.w.tisa', 'sw.w.kumi',
  'sw.w.mama', 'sw.w.baba', 'sw.w.mtoto', 'sw.w.watoto', 'sw.w.familia', 'sw.w.nyumba', 'sw.s.huyu-ni-mama-yangu', 'sw.s.huyu-ni-baba-yangu',
  'sw.w.kichwa', 'sw.w.mkono', 'sw.w.mguu', 'sw.w.jicho', 'sw.w.sikio', 'sw.w.pua', 'sw.w.tumbo',
]);
const out = process.argv[2] ?? 'worksheets';
fs.mkdirSync(out, { recursive: true });
const rows = sourceItems(sw).filter(({ item }) => STARTER.has(item.id));
// Skip languages whose bundled translations already cover most of the starter items.
const dir = path.join(__dirname, '../src/content/community');
const covered = new Set(fs.readdirSync(dir).filter((f) => {
  const tr = JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8'));
  return [...STARTER].filter((id) => tr[id]).length >= STARTER.size * 0.75;
}).map((f) => f.replace('.json', '')));
const langs = communityLanguages().filter((l) => !covered.has(l.id) && l.id !== 'xki');
for (const l of langs) {
  const csv = toCsv([WORKSHEET_HEADER, ...rows.map(({ unit, lesson, item }) => [item.id, `${unit.index + 1}. ${unit.titleEn}`, lesson.title, item.kind, item.en, item.t, item.kind === 'word' ? item.emoji ?? '' : '', '', ''])]);
  fs.writeFileSync(path.join(out, `LughaZetu-${l.name.replace(/[^A-Za-z]+/g, '')}-starter.csv`), csv);
}
console.log(`${langs.length} worksheets, ${rows.length} items each → ${out}`);
