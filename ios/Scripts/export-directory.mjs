import { readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const source = new URL('../../frontend/src/data/community-directory.ts', import.meta.url);
const target = new URL('../Basirah/Directory/directory.json', import.meta.url);
const json = async (path) => JSON.parse(await readFile(new URL(path, import.meta.url), 'utf8'));

const data = await import(source.href);
const listed = await json('./listed-professionals.json');
const coordinates = await json('./coordinates.json');

// A named person is only exported once they have agreed to be listed. Everyone else in the
// web data stays out of the app bundle entirely.
const allowed = new Set([...listed.organizations, ...listed.agreed]);
const everyone = [...data.HEALTH_PROFESSIONALS, ...data.LAWYERS];
const unknown = [...allowed].filter((name) => !everyone.some((person) => person.name === name));
if (unknown.length > 0) {
  throw new Error(`listed-professionals.json names nobody in the web data: ${unknown.join(', ')}`);
}
const listedOnly = (people) => people.filter((person) => allowed.has(person.name));

const directory = {
  compiled: data.DIRECTORY_COMPILED,
  business_notice: data.BUSINESS_NOTICE,
  professional_notice:
    'Each entry states what it is evidenced by. Individual professionals are listed only once they have agreed to appear.',
  businesses: data.BUSINESSES.map((business) => ({ ...business, ...coordinates[business.address] })),
  health_professionals: listedOnly(data.HEALTH_PROFESSIONALS),
  lawyers: listedOnly(data.LAWYERS),
};

await writeFile(target, `${JSON.stringify(directory, null, 2)}\n`);

const located = directory.businesses.filter((business) => business.latitude !== undefined).length;
console.log(
  `${directory.businesses.length} businesses (${located} with coordinates), ` +
    `${directory.health_professionals.length} health and ${directory.lawyers.length} legal listings, ` +
    `${everyone.length - directory.health_professionals.length - directory.lawyers.length} people left out ` +
    `-> ${fileURLToPath(target)}`,
);
