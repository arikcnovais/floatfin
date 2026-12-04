<script setup lang="ts">
import { ref } from 'vue'
import {
  apps,
  channels,
  command,
  facts,
  features,
  isoPattern,
  nav,
  site,
  verifyCommand,
} from './content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`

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
  <header class="sticky top-0 z-40 border-b border-black/10 bg-white/90 backdrop-blur dark:border-white/10 dark:bg-fb-ink/90">
    <div class="mx-auto flex max-w-5xl flex-wrap items-center gap-x-6 gap-y-2 px-6 py-3">
      <a class="flex items-center gap-2.5 text-lg font-bold text-fb-ink no-underline dark:text-white" href="#top">
        <img :src="asset('floatblue.png')" alt="" width="30" height="30" class="rounded-full">
        <span>Floatblue</span>
      </a>

      <nav class="order-3 flex w-full gap-5 overflow-x-auto text-sm md:order-none md:w-auto" aria-label="Sections">
        <a
          v-for="item in nav"
          :key="item.href"
          :href="item.href"
          class="whitespace-nowrap text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70 dark:hover:text-white"
        >{{ item.label }}</a>
      </nav>

      <div class="ml-auto flex items-center gap-2">
        <a
          :href="site.repo"
          class="hidden rounded border border-black/15 px-3 py-1.5 text-sm text-fb-ink no-underline hover:border-fb-blue hover:text-fb-blue sm:inline-block dark:border-white/20 dark:text-white"
          rel="noopener noreferrer"
        >GitHub</a>
        <a
          :href="site.latestIso"
          class="rounded bg-fb-blue px-3.5 py-1.5 text-sm font-semibold text-white no-underline hover:bg-fb-blue-dark"
          rel="noopener noreferrer"
        >Download</a>
      </div>
    </div>
  </header>

  <main id="top" class="mx-auto max-w-5xl px-6">
    <!-- Hero: what it is, what it costs, where to get it. -->
    <section class="py-14 md:py-20">
      <p class="text-xs font-bold uppercase tracking-[0.18em] text-fb-blue">Fedora Atomic · GNOME · bootc</p>
      <h1 class="mt-3 text-4xl font-bold leading-tight text-fb-ink md:text-5xl dark:text-white">
        {{ site.tagline }}
      </h1>
      <p class="mt-5 max-w-2xl text-lg text-fb-ink/80 dark:text-white/75">{{ site.summary }}</p>

      <div class="mt-8 flex flex-wrap gap-3">
        <a
          :href="site.latestIso"
          class="rounded bg-fb-blue px-5 py-2.5 font-semibold text-white no-underline hover:bg-fb-blue-dark"
          rel="noopener noreferrer"
        >Download the ISO</a>
        <a
          href="#download"
          class="rounded border border-black/15 px-5 py-2.5 font-semibold text-fb-ink no-underline hover:border-fb-blue hover:text-fb-blue dark:border-white/25 dark:text-white"
        >Install with bootc</a>
      </div>

      <dl class="mt-10 grid grid-cols-2 gap-x-8 gap-y-4 sm:grid-cols-4">
        <div v-for="fact in facts" :key="fact.term">
          <dt class="text-[0.7rem] font-bold uppercase tracking-[0.12em] text-fb-blue">{{ fact.term }}</dt>
          <dd class="mt-1 text-sm font-semibold text-fb-ink dark:text-white">{{ fact.detail }}</dd>
        </div>
      </dl>
    </section>

    <!-- What's inside: one line each, no essays. -->
    <section id="inside" class="border-t border-black/10 py-14 dark:border-white/10">
      <h2 class="text-2xl font-bold text-fb-ink dark:text-white">What’s inside</h2>
      <ul class="mt-8 grid list-none gap-x-10 gap-y-6 p-0 sm:grid-cols-2">
        <li v-for="feature in features" :key="feature.title">
          <h3 class="text-base font-bold text-fb-ink dark:text-white">{{ feature.title }}</h3>
          <p class="mt-1.5 text-sm leading-relaxed text-fb-ink/75 dark:text-white/70">{{ feature.body }}</p>
        </li>
      </ul>

      <div class="mt-10 grid gap-6 sm:grid-cols-2">
        <div v-for="group in apps" :key="group.group">
          <h3 class="text-xs font-bold uppercase tracking-[0.14em] text-fb-blue">{{ group.group }}</h3>
          <p class="mt-2 text-sm text-fb-ink/80 dark:text-white/70">{{ group.items.join(' · ') }}</p>
        </div>
      </div>

      <p class="mt-8 text-sm text-fb-ink/70 dark:text-white/60">
        The full list, including the MacBook and team variants, is in the
        <a :href="site.docs" class="text-fb-blue" rel="noopener noreferrer">user guide</a>.
      </p>
    </section>

    <!-- Download: ISO or switch. Both are one command or one click. -->
    <section id="download" class="border-t border-black/10 py-14 dark:border-white/10">
      <h2 class="text-2xl font-bold text-fb-ink dark:text-white">Download</h2>

      <div class="mt-8 grid gap-6 md:grid-cols-2">
        <div class="rounded-lg border border-black/10 p-6 dark:border-white/10">
          <h3 class="text-base font-bold text-fb-ink dark:text-white">Boot it: live ISO</h3>
          <p class="mt-2 text-sm text-fb-ink/75 dark:text-white/70">
            Installer ISOs for every channel, attached to a release instead of a seven-day artifact.
            Each release is named after the Fedora release, the build number and the day it was built:
            <code class="rounded bg-black/5 px-1.5 py-0.5 text-[0.85em] dark:bg-white/10">{{ isoPattern }}</code>.
          </p>
          <p class="mt-4 flex flex-wrap gap-3">
            <a
              :href="site.latestIso"
              class="rounded bg-fb-blue px-4 py-2 text-sm font-semibold text-white no-underline hover:bg-fb-blue-dark"
              rel="noopener noreferrer"
            >Latest release</a>
            <a
              :href="site.releases"
              class="rounded border border-black/15 px-4 py-2 text-sm font-semibold text-fb-ink no-underline hover:border-fb-blue hover:text-fb-blue dark:border-white/25 dark:text-white"
              rel="noopener noreferrer"
            >All releases</a>
          </p>
          <p class="mt-4 text-xs text-fb-ink/60 dark:text-white/50">
            A <code>sha256sum</code> checksum ships beside each ISO.
          </p>
        </div>

        <div class="rounded-lg border border-black/10 p-6 dark:border-white/10">
          <h3 class="text-base font-bold text-fb-ink dark:text-white">Switch an existing system</h3>
          <p class="mt-2 text-sm text-fb-ink/75 dark:text-white/70">
            From any Fedora Atomic, bootc or Universal Blue install. `/home` is untouched and the previous
            deployment stays in the boot menu.
          </p>
          <div class="relative mt-4">
            <pre class="m-0 overflow-x-auto rounded bg-fb-ink p-3 pr-14 text-[0.8rem] text-white"><code>{{ command }}</code></pre>
            <button
              type="button"
              class="absolute right-2 top-2 rounded border border-white/25 px-2 py-0.5 text-xs text-white/80 hover:border-white hover:text-white"
              @click="copy(command, 'switch')"
            >{{ copied === 'switch' ? 'Copied' : 'Copy' }}</button>
          </div>
          <div class="relative mt-3">
            <pre class="m-0 overflow-x-auto rounded bg-black/5 p-3 pr-14 text-[0.8rem] text-fb-ink dark:bg-white/10 dark:text-white"><code>{{ verifyCommand }}</code></pre>
            <button
              type="button"
              class="absolute right-2 top-2 rounded border border-black/20 px-2 py-0.5 text-xs text-fb-ink/70 hover:border-fb-blue hover:text-fb-blue dark:border-white/25 dark:text-white/70"
              @click="copy(verifyCommand, 'verify')"
            >{{ copied === 'verify' ? 'Copied' : 'Copy' }}</button>
          </div>
        </div>
      </div>
    </section>

    <!-- Channels: the one table a reader actually compares. -->
    <section id="channels" class="border-t border-black/10 py-14 dark:border-white/10">
      <h2 class="text-2xl font-bold text-fb-ink dark:text-white">Channels</h2>
      <div class="mt-6 overflow-x-auto rounded-lg border border-black/10 dark:border-white/10">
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
  </main>

  <footer class="border-t border-black/10 dark:border-white/10">
    <div class="mx-auto grid max-w-5xl gap-8 px-6 py-12 sm:grid-cols-2 lg:grid-cols-4">
      <div>
        <img :src="asset('floatblue.png')" alt="" width="40" height="40" class="rounded-full">
        <p class="mt-3 text-sm text-fb-ink/70 dark:text-white/60">
          A personal project, not a distribution. Built on Fedora, Universal Blue and BlueBuild.
        </p>
      </div>
      <div>
        <h2 class="text-xs font-bold uppercase tracking-[0.14em] text-fb-blue">Project</h2>
        <ul class="mt-3 space-y-2 p-0 text-sm">
          <li class="list-none"><a :href="site.repo" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Source</a></li>
          <li class="list-none"><a :href="site.docs" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">User guide</a></li>
          <li class="list-none"><a :href="site.releases" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Releases</a></li>
          <li class="list-none"><a :href="site.issues" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Issues</a></li>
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
          <li class="list-none"><a href="https://www.kali.org" class="text-fb-ink/80 no-underline hover:text-fb-blue dark:text-white/70" rel="noopener noreferrer">Kali Linux</a></li>
        </ul>
      </div>
    </div>

    <p class="mx-auto max-w-5xl border-t border-black/10 px-6 py-6 text-xs text-fb-ink/60 dark:border-white/10 dark:text-white/50">
      Static files, no tracker, no cookie. Not affiliated with Fedora, Universal Blue or the GNOME Foundation.
    </p>
  </footer>
</template>
