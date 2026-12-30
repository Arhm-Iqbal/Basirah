import { writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const source = new URL('../../frontend/src/data/community-directory.ts', import.meta.url);
const target = new URL('../Basirah/Directory/directory.json', import.meta.url);

const data = await import(source.href);

const directory = {
  compiled: data.DIRECTORY_COMPILED,
  business_notice: data.BUSINESS_NOTICE,
  professional_notice: data.PROFESSIONAL_NOTICE,
  businesses: data.BUSINESSES,
  health_professionals: data.HEALTH_PROFESSIONALS,
  lawyers: data.LAWYERS,
};

await writeFile(target, `${JSON.stringify(directory, null, 2)}\n`);

console.log(
  `${directory.businesses.length} businesses, ${directory.health_professionals.length} health professionals, ${directory.lawyers.length} lawyers -> ${fileURLToPath(target)}`,
);
