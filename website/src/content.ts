/**
 * Everything the landing page says, in one place.
 *
 * The page is one Vue component, so the copy lives here instead of in markup:
 * changing a sentence does not mean touching a template. Kali's and Bluefin's
 * sites are the model — a headline, a download, the install commands, and the
 * facts a reader needs before they commit, in that order and without filler.
 */

export const site = {
  name: 'Floatblue',
  tagline: 'Fedora Atomic with the desktop already done.',
  summary: 'GNOME on Silverblue, with Flat Remix, a dock, the apps for a working day and a security toolset. '
    + 'One image, atomic updates, no Fedora package patched.',
  repo: 'https://github.com/floatingskies/floatblue',
  docs: 'https://github.com/floatingskies/floatblue/blob/main/docs.md',
  issues: 'https://github.com/floatingskies/floatblue/issues',
  actions: 'https://github.com/floatingskies/floatblue/actions',
  isoRuns: 'https://github.com/floatingskies/floatblue/actions/workflows/build-iso.yml',
  releases: 'https://github.com/floatingskies/floatblue/releases',
  latestIso: 'https://github.com/floatingskies/floatblue/releases/latest',
  image: 'ghcr.io/floatingskies/floatblue',
}

export const nav = [
  { label: 'What’s inside', href: '#inside' },
  { label: 'Download', href: '#download' },
  { label: 'Channels', href: '#channels' },
  { label: 'Docs', href: site.docs },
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
  },
  {
    title: 'A dock and a tray that work',
    body: 'Dash to Dock, AppIndicator, Caffeine and the User Themes extension, enabled at the first login.',
  },
  {
    title: 'A security toolset',
    body: 'nmap, Wireshark, Suricata, YARA, radare2, Impacket, Hydra, Hashcat, Lynis, OpenSCAP and the rest of the package set.',
  },
  {
    title: 'Apps, not a menu of duplicates',
    body: 'One text editor, one calculator, one store: Floatblue’s own GTK4 apps where Fedora would ship a second.',
  },
  {
    title: 'Built to be updated',
    body: 'No Fedora package is replaced, so the next Silverblue build improves this image instead of fighting it.',
  },
  {
    title: 'Runs on old hardware',
    body: 'zram, earlyoom, thermal profiles and a performance mode for machines that shipped a few Fedora releases ago.',
  },
]

export const apps = [
  { group: 'Every day', items: ['Files', 'Ptyxis', 'Notes', 'Calendar', 'Papers', 'Calculator', 'Clocks', 'Firefox', 'Transmission'] },
  { group: 'Work', items: ['LibreOffice', 'Thunderbird', 'CherryTree', 'VSCodium', 'GIMP', 'Inkscape', 'OBS'] },
  { group: 'Security', items: ['Wireshark', 'nmap', 'Suricata', 'YARA', 'radare2', 'Impacket', 'Hydra', 'Hashcat'] },
  { group: 'System', items: ['Control Centre', 'Appearance', 'Bazaar', 'Refine', 'Flatseal', 'Mission Center'] },
]

export const channels = [
  { name: 'gts', base: 'Silverblue gts', moves: 'Slowest', for: 'Machines that should change only when the project does.' },
  { name: 'stable', base: 'Fedora 44', moves: 'Daily', for: 'Everyday use. This is the recommended channel.' },
  { name: 'latest', base: 'newest tag', moves: 'Daily', for: 'The newest base build.' },
]

export const command = `sudo bootc switch ${site.image}:stable
systemctl reboot`

export const verifyCommand = `cosign verify --key cosign.pub ${site.image}:stable`

export const isoPattern = 'floatblue-<fedora>-<build>-<day>-<channel>.iso'
