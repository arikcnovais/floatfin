/**
 * Everything the site says, in one place.
 *
 * The pages are thin: they lay this data out, so a sentence changes here and
 * nowhere else. The prose is deliberately close to docs.md — the site is the
 * short version of the guide, not a second, drifting copy.
 */

export const site = {
  name: 'Floatblue',
  tagline: 'Fedora Atomic with the desktop already done.',
  summary: 'GNOME on Silverblue, with Flat Remix, a dock, the apps for a working day and a security '
    + 'toolset. One image, atomic updates, no Fedora package patched.',
  repo: 'https://github.com/floatingskies/floatblue',
  docs: 'https://github.com/floatingskies/floatblue/blob/main/docs.md',
  issues: 'https://github.com/floatingskies/floatblue/issues',
  actions: 'https://github.com/floatingskies/floatblue/actions',
  isoRuns: 'https://github.com/floatingskies/floatblue/actions/workflows/build-iso.yml',
  releases: 'https://github.com/floatingskies/floatblue/releases',
  latestIso: 'https://github.com/floatingskies/floatblue/releases/latest',
  image: 'ghcr.io/floatingskies/floatblue',
}

export const pages = [
  { label: 'Home', to: '/' },
  { label: 'What’s inside', to: '/inside' },
  { label: 'Download', to: '/download' },
  { label: 'Docs', to: '/docs' },
  { label: 'About', to: '/about' },
]

export const facts = [
  { term: 'Base', detail: 'Silverblue / Fedora 44' },
  { term: 'Desktop', detail: 'GNOME on Wayland' },
  { term: 'Updates', detail: 'bootc, atomic' },
  { term: 'Desk', detail: 'Flat Remix, 8 accents' },
]

export const features = [
  {
    title: 'Flat Remix in eight colours',
    body: 'Blue, cyan, green, orange, red, teal, violet, yellow — light and dark sheets, one switch in Appearance.',
    tag: 'Theme',
  },
  {
    title: 'A dock and a tray that work',
    body: 'Dash to Dock, AppIndicator, Caffeine and the User Themes extension, enabled at the first login.',
    tag: 'Shell',
  },
  {
    title: 'A security toolset',
    body: 'nmap, Wireshark, Suricata, YARA, radare2, Impacket, Hydra, Hashcat, Lynis and OpenSCAP, ready on install.',
    tag: 'Security',
  },
  {
    title: 'Apps, not a menu of duplicates',
    body: 'One text editor, one calculator, one store: Floatblue’s own GTK4 apps where Fedora would ship a second.',
    tag: 'Apps',
  },
  {
    title: 'A security lab, with a gate',
    body: 'The red and blue team stacks are real tools, launched through an authorised-use prompt and kept in containers, not installed as root daemons. This is not a toy.',
    tag: 'Security',
  },
  {
    title: 'A dx tag for makers',
    body: 'Node.js and TypeScript, .NET and C#, Go, Rust, GTK headers, Android tools, Godot and Blender: one tag, no afternoon of layering packages.',
    tag: 'Developer',
  },
  {
    title: 'Built to be updated',
    body: 'No Fedora package is replaced, so the next Silverblue build improves this image instead of fighting it.',
    tag: 'Base',
  },
  {
    title: 'Runs on old hardware',
    body: 'zram, earlyoom, thermal profiles and a performance mode for machines that shipped a few Fedora releases ago.',
    tag: 'Hardware',
  },
]

export const apps = [
  {
    group: 'Every day',
    items: ['Files', 'Ptyxis', 'Notes', 'Calendar', 'Papers', 'Calculator', 'Clocks', 'Firefox', 'Transmission'],
  },
  {
    group: 'Work',
    items: ['LibreOffice', 'Thunderbird', 'CherryTree', 'VSCodium', 'GIMP', 'Inkscape', 'OBS'],
  },
  {
    group: 'Security',
    items: ['Wireshark', 'nmap', 'Suricata', 'YARA', 'radare2', 'Impacket', 'Hydra', 'Hashcat'],
  },
  {
    group: 'System',
    items: ['Control Centre', 'Appearance', 'Bazaar', 'Refine', 'Flatseal', 'Mission Center'],
  },
]

export const channels = [
  {
    name: 'gts',
    base: 'Silverblue gts',
    moves: 'Slowest',
    for: 'Machines that should change only when the project does.',
    recommended: false,
  },
  {
    name: 'stable',
    base: 'Fedora 44',
    moves: 'Daily',
    for: 'Everyday use. This is the recommended channel.',
    recommended: true,
  },
  {
    name: 'latest',
    base: 'Newest tag',
    moves: 'Daily',
    for: 'The newest base build, a little ahead of stable.',
    recommended: false,
  },
]

export const teamTags = [
  { name: 'red-team', note: 'Offensive tooling on top of stable.' },
  { name: 'blue-team', note: 'Detection and forensics on top of stable.' },
  { name: 'purple-team', note: 'Both sets, for people who switch sides.' },
  { name: 'dx', note: 'Node/TypeScript, .NET/C#, Go, Rust, GTK, Android and game development.' },
]

export const labTools = [
  { group: 'Red team', items: ['Metasploit', 'MITRE Caldera', 'Atomic Red Team', 'Sliver', 'BloodHound', 'Nmap', 'Impacket', 'Wireshark', 'Stratus Red Team', 'Garak'] },
  { group: 'Blue team', items: ['Wazuh', 'Splunk', 'Microsoft Sentinel', 'Elastic SIEM', 'TheHive', 'MISP', 'Zeek', 'Suricata', 'Volatility'] },
]

export const wallpapers = [
  { slug: 'abstract-blobs', label: 'Blobs' },
  { slug: 'abstract-morphogenesis', label: 'Morphogenesis' },
  { slug: 'abstract-blendpills', label: 'Blendpills' },
  { slug: 'abstract-lcd-rainbow', label: 'LCD rainbow' },
  { slug: 'brazil-amazonia', label: 'Amazonia, Brazil' },
  { slug: 'brazil-iguacu-falls', label: 'Iguaçu Falls, Brazil' },
  { slug: 'brazil-lencois-maranhenses', label: 'Lençóis Maranhenses, Brazil' },
  { slug: 'usa-sequoia', label: 'Sequoia, United States' },
  { slug: 'usa-pine', label: 'Pine, United States' },
  { slug: 'usa-redwood', label: 'Redwood, United States' },
  { slug: 'china-birch', label: 'Birch, China' },
  { slug: 'china-bamboo', label: 'Bamboo, China' },
  { slug: 'australia-beach', label: 'Beach, Australia' },
  { slug: 'australia-canyon-badlands', label: 'Canyon badlands, Australia' },
]

export const repos = [
  {
    name: 'floatblue',
    what: 'The image: BlueBuild recipes, system files, workflows and the ISO build.',
    url: 'https://github.com/floatingskies/floatblue',
  },
  {
    name: 'floatblue-components',
    what: 'The GTK4 desktop components the shipped apps are built from.',
    url: 'https://github.com/float-labs-devel/floatblue-components',
  },
  {
    name: 'floatblue-apps',
    what: 'Notes, Calculator, Clocks, Control Centre and the rest of the apps.',
    url: 'https://github.com/float-labs-devel/floatblue-apps',
  },
  {
    name: 'yogurt',
    what: 'The CLI: themes, wallpapers, layouts, diagnostics, Waydroid and the tour.',
    url: 'https://github.com/float-labs-devel/yogurt',
  },
]

export const command = `sudo bootc switch ${site.image}:stable
systemctl reboot`

export const ostreeCommand = `sudo rpm-ostree rebase ostree-image-signed:docker://${site.image}:stable
systemctl reboot`

export const verifyCommand = `cosign verify --key cosign.pub ${site.image}:stable`

export const isoPattern = 'floatblue-<fedora>-<build>-<day>-<channel>.iso'

export const workflows = [
  'Build daily images',
  'Build live ISOs',
  'Validate recipes',
  'Publish the website',
]

export const docsNav = [
  { id: 'quick-start', label: 'Quick start' },
  { id: 'install-iso', label: 'Install from the ISO' },
  { id: 'channels', label: 'Channels and team tags' },
  { id: 'updates', label: 'Updates and rollback' },
  { id: 'theming', label: 'Colours and wallpapers' },
  { id: 'yogurt', label: 'The yogurt command' },
  { id: 'home', label: 'Home, Flatpaks and Homebrew' },
  { id: 'troubleshooting', label: 'Troubleshooting' },
  { id: 'help', label: 'Getting help' },
]

export const quickSteps = [
  {
    title: 'Boot the ISO',
    body: 'Write a release ISO to a USB stick, boot it, and install. The installer is Anaconda, the one Fedora ships.',
  },
  {
    title: 'Or switch an existing system',
    body: 'From Fedora Atomic, bootc or Universal Blue, one command rebases the machine and keeps /home.',
  },
  {
    title: 'Log in once',
    body: 'The first login applies the theme, wallpaper and extensions. The welcome tour opens the rest.',
  },
]

export const faq = [
  {
    q: 'Is this an official Fedora or Universal Blue image?',
    a: 'No. It is a personal project built on Universal Blue’s Silverblue main with BlueBuild. Nothing here speaks for Fedora, Universal Blue or the GNOME Foundation.',
  },
  {
    q: 'Does switching keep my files?',
    a: 'Yes. /home is never part of the image, and the previous deployment stays in the boot menu, so a switch is reversible.',
  },
  {
    q: 'Why are the ISOs split into parts?',
    a: 'A live image is around 7 GB and GitHub refuses a release asset of 2 GB or more, so each ISO ships as numbered parts of about 1.9 GB. Join them before writing a stick — a part on its own is not bootable.',
  },
  {
    q: 'Can I still run flatblue-compatible commands?',
    a: 'The CLI is called yogurt. /usr/bin/floatblue is installed as a shim that forwards to it, so older notes keep working.',
  },
]
