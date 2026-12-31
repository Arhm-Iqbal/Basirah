import { execFileSync } from 'node:child_process';
import { copyFileSync, mkdirSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

// App Store Connect wants 6.9-inch iPhone screenshots, which is this simulator's screen.
const device = process.argv[2] ?? 'iPhone 17 Pro Max';
const ios = fileURLToPath(new URL('..', import.meta.url));
const target = join(ios, 'AppStore', 'Screenshots');
const work = mkdtempSync(join(tmpdir(), 'basirah-screenshots-'));
const result = join(work, 'result.xcresult');
const attachments = join(work, 'attachments');
const run = (command, ...args) => execFileSync(command, args, { cwd: ios, stdio: 'inherit' });

try {
  execFileSync('xcrun', ['simctl', 'boot', device], { stdio: 'ignore' });
} catch {
  // Already booted.
}
run('xcrun', 'simctl', 'bootstatus', device);
run(
  ...['xcrun', 'simctl', 'status_bar', device, 'override', '--time', '9:41'],
  ...['--batteryState', 'discharging', '--batteryLevel', '100', '--wifiBars', '3', '--cellularBars', '4'],
);

try {
  run(
    ...['xcodebuild', 'test', '-quiet', '-project', 'Basirah.xcodeproj', '-scheme', 'Basirah'],
    ...['-destination', `name=${device}`, '-resultBundlePath', result],
    '-only-testing:BasirahUITests/StoreScreenshotTests',
  );
  run('xcrun', 'xcresulttool', 'export', 'attachments', '--path', result, '--output-path', attachments);

  const tests = JSON.parse(readFileSync(join(attachments, 'manifest.json'), 'utf8'));
  rmSync(target, { recursive: true, force: true });
  mkdirSync(target, { recursive: true });
  for (const attachment of tests.flatMap((test) => test.attachments)) {
    const name = /^Store (\d) ([A-Za-z]+)/.exec(attachment.suggestedHumanReadableName);
    if (!name) continue;
    const file = `${name[1]}-${name[2].toLowerCase()}.png`;
    copyFileSync(join(attachments, attachment.exportedFileName), join(target, file));
    console.log(`AppStore/Screenshots/${file}`);
  }
} finally {
  run('xcrun', 'simctl', 'status_bar', device, 'clear');
  rmSync(work, { recursive: true, force: true });
}
