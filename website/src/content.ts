/**
 * Everything the landing page says, in one place.
 *
 * The page is one Vue component, so the copy lives here instead of in markup:
 * changing a sentence or adding a wallpaper does not mean touching a template.
 * The wallpaper list is the image's own list, kept in the same order the
 * Background picker sorts it.
 */

export interface Wallpaper {
  name: string
  label: string
  group: string
}

export const site = {
  name: 'Floatblue',
  tagline: 'A GNOME image with the desktop already set up.',
  repo: 'https://github.com/floatingskies/floatblue',
  docs: 'https://github.com/floatingskies/floatblue/blob/main/docs.md',
  issues: 'https://github.com/floatingskies/floatblue/issues',
  actions: 'https://github.com/floatingskies/floatblue/actions',
  isoRuns: 'https://github.com/floatingskies/floatblue/actions/workflows/build-iso.yml',
  image: 'ghcr.io/floatingskies/floatblue',
}

export const nav = [
  { label: 'Look', href: '#look' },
  { label: 'Apps', href: '#apps' },
  { label: 'Wallpapers', href: '#wallpapers' },
  { label: 'Channels', href: '#channels' },
  { label: 'Install', href: '#install' },
]

export const facts = [
  { term: 'Base', detail: 'Silverblue main' },
  { term: 'Channels', detail: 'gts · stable · latest' },
  { term: 'Updates', detail: 'bootc, atomic' },
  { term: 'Desktop', detail: 'GNOME on Wayland' },
]

export const features = [
  {
    title: 'Flat Remix, eight accents',
    body: 'Blue, cyan, green, orange, red, teal, violet and yellow, each with a light and a dark GTK sheet. The panel uses Flat Remix’s own sheet and follows day and night; GTK4 apps read Flat Remix’s libadwaita stylesheet, so they follow the theme instead of falling back to Adwaita.',
  },
  {
    title: 'GNOME defaults, not patches',
    body: 'The desktop reads its defaults from /etc and its themes from /usr/share. No Fedora package is replaced, so an update from the base improves the image instead of fighting it.',
  },
  {
    title: 'An icon suite of its own',
    body: 'Every Floatblue app is one picture: the blue tile, the object that says what it does, and the Floatblue mark. Third-party apps keep the icons their packages ship.',
  },
  {
    title: 'A security toolset',
    body: 'AIDE, auditd, rkhunter, Lynis, ClamAV, YARA, Suricata, OpenSCAP, nmap, masscan, aircrack-ng, Hydra, John, Hashcat, radare2, Impacket, Scapy, Wireshark and tcpdump — every package available in both Fedora channels.',
  },
  {
    title: 'Kali’s working set',
    body: 'CherryTree for notes, VSCodium for code, and the command-line tools above: the things a Kali install puts in front of you, without a second package manager or a third-party repository.',
  },
  {
    title: 'Built for old hardware too',
    body: 'zram, earlyoom, thermal management, power profiles and a performance mode that turns animations down. The image boots on a laptop that was not new when Fedora 44 shipped.',
  },
]

export const apps = [
  {
    group: 'Every day',
    items: ['Files', 'Ptyxis', 'Notes', 'Papers', 'Loupe', 'Calculator', 'Clocks', 'Web Apps', 'Weather', 'Maps', 'Firefox', 'Transmission'],
  },
  {
    group: 'Work',
    items: ['LibreOffice', 'Thunderbird', 'CherryTree', 'VSCodium', 'GIMP', 'Inkscape', 'OBS Studio', 'Snapshot'],
  },
  {
    group: 'Games',
    items: ['Steam', 'Heroic', 'Lutris', 'Bottles', 'ProtonUp-Qt', 'RetroArch', 'GameMode', 'Gamescope', 'MangoHud'],
  },
  {
    group: 'System',
    items: ['Floatblue Control Centre', 'Floatblue Appearance', 'Bazaar', 'Refine', 'Extension Manager', 'Flatseal', 'Warehouse', 'Mission Center'],
  },
]

export const channels = [
  { name: 'gts', base: 'Silverblue main, gts tag', moves: 'Slowest', for: 'Machines that should change only when the project does.' },
  { name: 'stable', base: 'Silverblue main, Fedora 44', moves: 'Daily', for: 'Everyday use.' },
  { name: 'latest', base: 'Silverblue main, newest tag', moves: 'Daily', for: 'The newest build of the current base.' },
]

export const command = `sudo bootc switch ${site.image}:stable
systemctl reboot`

export const verifyCommand = `cosign verify --key cosign.pub ${site.image}:stable`

export const cli = [
  ['floatblue wallpaper next', 'cycle the shipped set'],
  ['floatblue theme color teal', 'one of eight accents'],
  ['floatblue appearance layout', 'gnome, macos, windows, android'],
  ['floatblue performance on', 'quieter animations'],
  ['floatblue centre', 'updates, firewall, Flatpaks, guide'],
  ['floatblue doctor', 'check the theme and the shell'],
]

const places: Array<[string, string]> = [
  ['brazil-amazonia', 'Amazonia'],
  ['brazil-iguacu-falls', 'Iguazu Falls'],
  ['brazil-lencois-maranhenses', 'Lencois Maranhenses'],
  ['usa-sequoia', 'Sequoia'],
  ['usa-pine', 'Pine forest'],
  ['usa-redwood', 'Redwood'],
  ['china-birch', 'Birch grove'],
  ['china-bamboo', 'Bamboo grove'],
  ['australia-beach', 'Australian coast'],
  ['australia-canyon-badlands', 'Bungle Bungles'],
]

const kali: Array<[string, string]> = [
  ['kali-aqua', 'Aqua'],
  ['kali-actiniaria', 'Actiniaria'],
  ['kali-blur', 'Blur'],
  ['kali-cubes', 'Cubes'],
  ['kali-grid', 'Grid'],
  ['kali-laminaria', 'Laminaria'],
]

export const wallpapers: Wallpaper[] = [
  ...places.flatMap(([stem, label]): Wallpaper[] => [
    { name: `wall-${stem}-day.jpg`, label: `${label}, day`, group: 'Places' },
    { name: `wall-${stem}-night.jpg`, label: `${label}, night`, group: 'Places' },
  ]),
  ...kali.map(([stem, label]) => ({ name: `wall-${stem}.jpg`, label: `Kali ${label.toLowerCase()}`, group: 'Kali' })),
]
