/**
 * Turns a filled-in worksheet into bundled lessons: src/content/community/<lang>.json (merged with any existing file).
 * Usage: npx tsx scripts/import-worksheet.ts <lang-id> <worksheet.csv>
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
import { languageById } from '../src/content/languages';
import { readWorksheet } from '../src/lib/worksheet';

const [lang, file] = process.argv.slice(2);
if (!lang || !file || !languageById(lang)) { console.error('Usage: npx tsx scripts/import-worksheet.ts <lang-id> <worksheet.csv>'); process.exit(1); }
const target = path.join(__dirname, '../src/content/community', `${lang}.json`);
const existing = fs.existsSync(target) ? JSON.parse(fs.readFileSync(target, 'utf8')) : {};
const incoming = readWorksheet(fs.readFileSync(file, 'utf8'));
fs.writeFileSync(target, JSON.stringify({ ...existing, ...incoming }, null, 1) + '\n');
console.log(`${languageById(lang)!.name}: ${Object.keys(incoming).length} translations imported → ${path.relative(process.cwd(), target)}`);
