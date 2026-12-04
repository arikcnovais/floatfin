<script setup lang="ts">
import { computed, ref } from 'vue'
import {
  apps,
  channels,
  cli,
  command,
  facts,
  features,
  nav,
  site,
  verifyCommand,
  wallpapers,
} from './content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`

const wallpaperFilter = ref<'All' | 'Places' | 'Kali'>('All')
const shown = computed(() =>
  wallpaperFilter.value === 'All'
    ? wallpapers
    : wallpapers.filter(w => w.group === wallpaperFilter.value),
)

const copied = ref('')
async function copy(text: string, key: string) {
  try {
    await navigator.clipboard.writeText(text)
    copied.value = key
    setTimeout(() => { copied.value = '' }, 1800)
  }
  catch {
    copied.value = ''
  }
}
</script>

<template>
  <a
    href="#install"
    class="sr-only focus:not-sr-only focus:absolute focus:left-4 focus:top-4 focus:z-50 focus:rounded focus:bg-fb-blue focus:px-4 focus:py-2 focus:text-white"
  >
    Skip to install
  </a>

  <header class="sticky top-0 z-40 border-b border-black/10 bg-white/85 backdrop-blur dark:border-white/10 dark:bg-fb-ink/85">
    <div class="mx-auto flex max-w-6xl flex-wrap items-center gap-4 px-6 py-3">
      <a class="flex items-center gap-2.5 text-lg font-bold text-fb-ink no-underline dark:text-white" href="#top">
        <img :src="asset('floatblue.png')" alt="" width="32" height="32" class="rounded-full">
        <span>Floatblue</span>
      </a>

      <nav class="order-3 flex w-full gap-5 overflow-x-auto text-sm md:order-none md:ml-auto md:w-auto" aria-label="Sections">
        <a
          v-for="item in nav"
          :key="item.href"
          :href="item.href"
          class="whitespace-nowrap text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70 dark:hover:text-white"
        >{{ item.label }}</a>
      </nav>

      <a
        :href="site.repo"
        class="ml-auto inline-flex items-center gap-2 rounded border border-black/15 px-3 py-1.5 text-sm text-fb-ink no-underline hover:border-fb-blue hover:text-fb-blue dark:border-white/20 dark:text-white md:ml-0"
        rel="noopener noreferrer"
      >
        <svg viewBox="0 0 16 16" width="16" height="16" aria-hidden="true" fill="currentColor">
          <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27s1.36.09 2 .27c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8Z" />
        </svg>
        GitHub
      </a>
    </div>
  </header>

  <main id="top">
    <!-- Hero -->
    <section class="mx-auto grid max-w-6xl items-center gap-10 px-6 py-16 md:grid-cols-[1.1fr_1fr] md:py-24">
      <div>
        <p class="mb-3 text-xs font-bold uppercase tracking-[0.18em] text-fb-blue">Fedora Atomic · GNOME · bootc</p>
        <h1 class="text-4xl font-bold leading-tight text-fb-ink md:text-5xl dark:text-white">
          {{ site.tagline }}
        </h1>
        <p class="mt-5 max-w-xl text-lg text-fb-ink/80 dark:text-white/75">
          Silverblue’s base brings the codecs, drivers and automatic updates. Floatblue adds what comes after an
          install: Flat Remix in eight colours, a dock, the apps a day needs, a security toolset, and a GTK4 app for
          the whole look. Nothing of Fedora is patched, so the next update improves the image instead of undoing it.
        </p>

        <div class="mt-8 flex flex-wrap gap-3">
          <a
            href="#install"
            class="rounded bg-fb-blue px-5 py-2.5 font-semibold text-white no-underline hover:bg-fb-blue-dark"
          >Install it</a>
          <a
            :href="site.docs"
            class="rounded border border-black/15 px-5 py-2.5 font-semibold text-fb-ink no-underline hover:border-fb-blue hover:text-fb-blue dark:border-white/25 dark:text-white"
            rel="noopener noreferrer"
          >Read the manual</a>
        </div>

        <dl class="mt-10 grid grid-cols-2 gap-x-8 gap-y-4 sm:grid-cols-4">
          <div v-for="fact in facts" :key="fact.term">
            <dt class="text-[0.7rem] font-bold uppercase tracking-[0.12em] text-fb-blue">{{ fact.term }}</dt>
            <dd class="mt-1 text-sm font-semibold text-fb-ink dark:text-white">{{ fact.detail }}</dd>
          </div>
        </dl>
      </div>

      <figure class="m-0">
        <div class="overflow-hidden rounded-lg border border-black/10 shadow-lg dark:border-white/10">
          <img
            :src="asset('wall-brazil-lencois-maranhenses-day.jpg')"
            alt="White dunes and blue lagoons at Lencois Maranhenses, the default Floatblue wallpaper"
            width="1200" height="675" class="block h-auto w-full"
          >
        </div>
        <figcaption class="mt-3 text-sm text-fb-ink/70 dark:text-white/60">
          The desktop opens on the Lencois Maranhenses. Change it with
          <code class="rounded bg-black/5 px-1.5 py-0.5 text-[0.85em] dark:bg-white/10">floatblue wallpaper</code>.
        </figcaption>
      </figure>
    </section>

    <!-- Look -->
    <section id="look" class="border-y border-black/10 bg-white py-16 dark:border-white/10 dark:bg-white/5">
      <div class="mx-auto max-w-6xl px-6">
        <h2 class="text-3xl font-bold text-fb-ink dark:text-white">The look, and the work behind it</h2>
        <p class="mt-3 max-w-2xl text-fb-ink/75 dark:text-white/70">
          A desktop with one visual language: flat, one accent, no second toolkit.
        </p>

        <div class="mt-10 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
          <article
            v-for="feature in features"
            :key="feature.title"
            class="rounded-lg border border-black/10 bg-fb-paper p-6 dark:border-white/10 dark:bg-fb-ink"
          >
            <h3 class="text-base font-bold text-fb-ink dark:text-white">{{ feature.title }}</h3>
            <p class="mt-2 text-sm leading-relaxed text-fb-ink/75 dark:text-white/70">{{ feature.body }}</p>
          </article>
        </div>
      </div>
    </section>

    <!-- Apps -->
    <section id="apps" class="mx-auto max-w-6xl px-6 py-16">
      <h2 class="text-3xl font-bold text-fb-ink dark:text-white">What is installed</h2>
      <p class="mt-3 max-w-2xl text-fb-ink/75 dark:text-white/70">
        Chosen the way the desktop is: native GTK4 where Fedora packages one, Flatpak for the suites that update on
        their own. Nothing is duplicated just to fill a menu.
      </p>

      <div class="mt-10 grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
        <div v-for="group in apps" :key="group.group">
          <h3 class="text-xs font-bold uppercase tracking-[0.14em] text-fb-blue">{{ group.group }}</h3>
          <ul class="mt-3 space-y-1.5 p-0 text-sm text-fb-ink/80 dark:text-white/70">
            <li v-for="item in group.items" :key="item" class="list-none">{{ item }}</li>
          </ul>
        </div>
      </div>

      <div class="mt-12 rounded-lg border border-black/10 bg-white p-6 dark:border-white/10 dark:bg-white/5">
        <h3 class="text-sm font-bold uppercase tracking-[0.14em] text-fb-blue">The command</h3>
        <dl class="mt-4 grid gap-x-10 gap-y-2 sm:grid-cols-2">
          <div v-for="[cmd, note] in cli" :key="cmd" class="flex flex-wrap items-baseline justify-between gap-2 border-b border-black/5 py-1.5 dark:border-white/10">
            <dt><code class="font-mono text-[0.85rem] text-fb-ink dark:text-white">{{ cmd }}</code></dt>
            <dd class="text-sm text-fb-ink/65 dark:text-white/60">{{ note }}</dd>
          </div>
        </dl>
      </div>
    </section>

    <!-- Wallpapers -->
    <section id="wallpapers" class="border-y border-black/10 bg-white py-16 dark:border-white/10 dark:bg-white/5">
      <div class="mx-auto max-w-6xl px-6">
        <div class="flex flex-wrap items-end justify-between gap-4">
          <div>
            <h2 class="text-3xl font-bold text-fb-ink dark:text-white">26 wallpapers</h2>
            <p class="mt-3 max-w-2xl text-fb-ink/75 dark:text-white/70">
              Twenty photographs of ten places, each as a day and a night picture, and six of Kali’s own wallpapers
              cropped free of the Kali mark. Every one is listed for the Background picker with its photographer and
              licence.
            </p>
          </div>
          <div class="flex gap-2">
            <button
              v-for="option in ['All', 'Places', 'Kali'] as const"
              :key="option"
              type="button"
              class="rounded-full border px-3.5 py-1.5 text-sm"
              :class="wallpaperFilter === option
                ? 'border-fb-blue bg-fb-blue text-white'
                : 'border-black/15 text-fb-ink/75 hover:border-fb-blue hover:text-fb-blue dark:border-white/25 dark:text-white/70'"
              @click="wallpaperFilter = option"
            >{{ option }}</button>
          </div>
        </div>

        <ul class="mt-8 grid list-none grid-cols-2 gap-3 p-0 sm:grid-cols-3 lg:grid-cols-4">
          <li
            v-for="wall in shown"
            :key="wall.name"
            class="overflow-hidden rounded border border-black/10 bg-fb-paper dark:border-white/10 dark:bg-fb-ink"
          >
            <img
              :src="asset(wall.name)"
              :alt="wall.label"
              width="760" height="428" loading="lazy"
              class="block aspect-video w-full object-cover"
            >
            <p class="m-0 px-3 pb-2.5 pt-2 text-sm font-medium text-fb-ink dark:text-white">{{ wall.label }}</p>
          </li>
        </ul>
      </div>
    </section>

    <!-- Channels -->
    <section id="channels" class="mx-auto max-w-6xl px-6 py-16">
      <h2 class="text-3xl font-bold text-fb-ink dark:text-white">Three channels</h2>
      <p class="mt-3 max-w-2xl text-fb-ink/75 dark:text-white/70">
        The same desktop in all of them. What changes is the base: how fast it moves.
      </p>

      <div class="mt-8 overflow-x-auto rounded-lg border border-black/10 dark:border-white/10">
        <table class="w-full border-collapse text-left text-sm">
          <thead>
            <tr class="bg-black/[0.03] dark:bg-white/5">
              <th class="px-4 py-3 text-xs font-bold uppercase tracking-[0.12em] text-fb-blue">Channel</th>
              <th class="px-4 py-3 text-xs font-bold uppercase tracking-[0.12em] text-fb-blue">Base</th>
              <th class="px-4 py-3 text-xs font-bold uppercase tracking-[0.12em] text-fb-blue">Moves</th>
              <th class="px-4 py-3 text-xs font-bold uppercase tracking-[0.12em] text-fb-blue">For</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="channel in channels" :key="channel.name" class="border-t border-black/5 dark:border-white/10">
              <td class="px-4 py-3"><code class="text-fb-ink dark:text-white">{{ channel.name }}</code></td>
              <td class="px-4 py-3 text-fb-ink/80 dark:text-white/70">{{ channel.base }}</td>
              <td class="px-4 py-3 text-fb-ink/80 dark:text-white/70">{{ channel.moves }}</td>
              <td class="px-4 py-3 text-fb-ink/80 dark:text-white/70">{{ channel.for }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>

    <!-- Install -->
    <section id="install" class="border-y border-black/10 bg-white py-16 dark:border-white/10 dark:bg-white/5">
      <div class="mx-auto max-w-4xl px-6">
        <h2 class="text-3xl font-bold text-fb-ink dark:text-white">Install</h2>
        <p class="mt-3 text-fb-ink/75 dark:text-white/70">
          From any Fedora Atomic, bootc or Universal Blue system. Your home directory is untouched, and the previous
          deployment stays in the boot menu.
        </p>

        <div class="relative mt-6">
          <pre class="m-0 overflow-x-auto rounded-lg bg-fb-ink p-4 pr-16 text-sm text-white"><code>{{ command }}</code></pre>
          <button
            type="button"
            class="absolute right-3 top-3 rounded border border-white/25 px-2 py-1 text-xs text-white/80 hover:border-white hover:text-white"
            @click="copy(command, 'switch')"
          >{{ copied === 'switch' ? 'Copied' : 'Copy' }}</button>
        </div>

        <p class="mt-6 text-sm text-fb-ink/75 dark:text-white/70">
          Swap <code class="rounded bg-black/5 px-1.5 py-0.5 dark:bg-white/10">stable</code> for
          <code class="rounded bg-black/5 px-1.5 py-0.5 dark:bg-white/10">latest</code> or
          <code class="rounded bg-black/5 px-1.5 py-0.5 dark:bg-white/10">gts</code>. To check a published image:
        </p>

        <div class="relative mt-3">
          <pre class="m-0 overflow-x-auto rounded-lg bg-fb-ink p-4 pr-16 text-sm text-white"><code>{{ verifyCommand }}</code></pre>
          <button
            type="button"
            class="absolute right-3 top-3 rounded border border-white/25 px-2 py-1 text-xs text-white/80 hover:border-white hover:text-white"
            @click="copy(verifyCommand, 'verify')"
          >{{ copied === 'verify' ? 'Copied' : 'Copy' }}</button>
        </div>

        <p class="mt-6 text-sm text-fb-ink/75 dark:text-white/70">
          There are live ISO builds too:
          <a :href="site.isoRuns" class="text-fb-blue" rel="noopener noreferrer">the Build Live ISOs workflow</a>
          publishes <code class="rounded bg-black/5 px-1.5 py-0.5 dark:bg-white/10">floatblue-&lt;channel&gt;-live-amd64.iso</code>
          with a checksum, and it expires after seven days. Boot it, or try it in a VM first.
        </p>
      </div>
    </section>

    <!-- Footer -->
    <footer class="mx-auto max-w-6xl px-6 py-14">
      <div class="grid gap-8 sm:grid-cols-2 lg:grid-cols-4">
        <div>
          <img :src="asset('floatblue.png')" alt="" width="44" height="44" class="rounded-full">
          <p class="mt-3 text-sm text-fb-ink/70 dark:text-white/60">
            A personal project, not a distribution. Built on Fedora, Universal Blue and BlueBuild.
          </p>
        </div>
        <div>
          <h2 class="text-xs font-bold uppercase tracking-[0.14em] text-fb-blue">Project</h2>
          <ul class="mt-3 space-y-2 p-0 text-sm">
            <li class="list-none"><a :href="site.repo" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Source</a></li>
            <li class="list-none"><a :href="site.docs" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">User guide</a></li>
            <li class="list-none"><a :href="site.issues" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Issues</a></li>
            <li class="list-none"><a :href="site.actions" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Builds</a></li>
          </ul>
        </div>
        <div>
          <h2 class="text-xs font-bold uppercase tracking-[0.14em] text-fb-blue">Built on</h2>
          <ul class="mt-3 space-y-2 p-0 text-sm">
            <li class="list-none"><a href="https://fedoraproject.org" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Fedora</a></li>
            <li class="list-none"><a href="https://universal-blue.org" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Universal Blue</a></li>
            <li class="list-none"><a href="https://blue-build.org" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">BlueBuild</a></li>
            <li class="list-none"><a href="https://www.gnome.org" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">GNOME</a></li>
          </ul>
        </div>
        <div>
          <h2 class="text-xs font-bold uppercase tracking-[0.14em] text-fb-blue">Credits</h2>
          <ul class="mt-3 space-y-2 p-0 text-sm">
            <li class="list-none"><a href="https://github.com/daniruiz/flat-remix-gtk" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Flat Remix</a></li>
            <li class="list-none"><a href="https://rsms.me/inter/" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Inter</a></li>
            <li class="list-none"><a href="https://www.jetbrains.com/lp/mono/" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">JetBrains Mono</a></li>
            <li class="list-none"><a href="https://www.kali.org" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Kali Linux</a></li>
          </ul>
        </div>
      </div>

      <p class="mt-10 border-t border-black/10 pt-6 text-xs text-fb-ink/60 dark:border-white/10 dark:text-white/50">
        Static files, no tracker, no cookie, no framework beyond Vue. Wallpaper photographs and their licences are in
        the user guide. Not affiliated with Fedora, Universal Blue or the GNOME Foundation.
      </p>
    </footer>
  </main>
</template>
