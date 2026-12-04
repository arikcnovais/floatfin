<script setup lang="ts">
import { ref } from 'vue'
import CommandBlock from '../components/CommandBlock.vue'
import { command, facts, features, site, wallpapers } from '../content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`

const mode = ref<'day' | 'night'>('day')
const defaultWall = wallpapers.find(w => w.slug === 'brazil-lencois-maranhenses') ?? wallpapers[0]

const highlights = features.slice(0, 3)
</script>

<template>
  <div class="wrap">
    <section class="hero">
      <div>
        <span class="eyebrow">Fedora Atomic · GNOME · bootc</span>
        <h1 class="h-hero">{{ site.tagline }}</h1>
        <p class="lede" style="margin-top: 1.35rem">{{ site.summary }}</p>

        <div class="hero-actions">
          <RouterLink class="btn btn-primary btn-lg" to="/download">Download the ISO</RouterLink>
          <RouterLink class="btn btn-quiet btn-lg" to="/download#switch">Switch an existing system</RouterLink>
        </div>

        <p class="hero-note">
          Free to install, no account, no tracker. <RouterLink to="/docs">Read the guide</RouterLink> first
          if you have never used an atomic Fedora.
        </p>

        <dl class="fact-list">
          <div v-for="fact in facts" :key="fact.term">
            <dt>{{ fact.term }}</dt>
            <dd>{{ fact.detail }}</dd>
          </div>
        </dl>
      </div>

      <figure class="shot" style="margin: 0">
        <div class="shot-bar">
          <i /><i /><i />
          <span>Floatblue · {{ mode === 'day' ? 'light' : 'dark' }}</span>
        </div>
        <img
          class="shot-frame"
          :src="asset(`wall-${defaultWall.slug}-${mode}.jpg`)"
          :alt="`Default ${mode} wallpaper: ${defaultWall.label}`"
          width="760"
          height="475"
          fetchpriority="high"
        >
        <figcaption class="shot-caption">
          <span>Wallpaper · {{ defaultWall.label }}</span>
          <span class="segmented">
            <button type="button" :aria-pressed="mode === 'day'" @click="mode = 'day'">Day</button>
            <button type="button" :aria-pressed="mode === 'night'" @click="mode = 'night'">Night</button>
          </span>
        </figcaption>
      </figure>
    </section>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">Why this image exists</h2>
        <p>Three decisions every atomic desktop leaves to you, made once so a reinstall is not a setup day.</p>
      </div>

      <div class="grid grid-3">
        <article v-for="item in highlights" :key="item.title" class="card">
          <span class="card-tag">{{ item.tag }}</span>
          <h3>{{ item.title }}</h3>
          <p>{{ item.body }}</p>
        </article>
      </div>

      <p style="margin-top: 1.5rem; font-size: 0.92rem">
        <RouterLink to="/inside">Everything that ships in the image →</RouterLink>
      </p>
    </section>

    <section class="section">
      <div class="two-col">
        <div>
          <span class="eyebrow">Two ways in</span>
          <h2 class="h-section">Install, or move the system you have</h2>
          <p style="margin-top: 1rem; color: var(--muted)">
            The ISO is there for a machine that has no Fedora yet. On an existing atomic system one
            command is enough, and the deployment you came from stays in the boot menu.
          </p>
          <p style="margin-top: 1.5rem; display: flex; flex-wrap: wrap; gap: 0.6rem">
            <RouterLink class="btn btn-quiet" to="/download">How to install</RouterLink>
            <a class="btn btn-quiet" :href="site.latestIso" rel="noopener noreferrer">Latest release</a>
          </p>
        </div>

        <CommandBlock label="Switch from Fedora Atomic" :text="command" />
      </div>
    </section>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">A desktop you can look at</h2>
        <p>The wallpapers are photographs, shipped day and night with the image. The theme follows the accent you pick.</p>
      </div>

      <div class="gallery">
        <figure v-for="wall in wallpapers.slice(0, 4)" :key="wall.slug">
          <img :src="asset(`wall-${wall.slug}-day.jpg`)" :alt="wall.label" loading="lazy" width="440" height="275">
          <figcaption>{{ wall.label }}</figcaption>
        </figure>
      </div>

      <p style="margin-top: 1.5rem; font-size: 0.92rem">
        <RouterLink to="/inside#wallpapers">All ten wallpapers, day and night →</RouterLink>
      </p>
    </section>

    <section class="section">
      <div class="card card-flat" style="padding: clamp(1.5rem, 4vw, 2.5rem); gap: 0.8rem">
        <span class="eyebrow" style="margin: 0">Next step</span>
        <h2 class="h-section">Try it on a spare machine, or in a VM</h2>
        <p style="max-width: 42rem">
          Boot the live image, install it, and decide after a week. Updates arrive as whole images, so rolling
          back is one reboot from the boot menu.
        </p>
        <p style="margin-top: 0.6rem; display: flex; flex-wrap: wrap; gap: 0.6rem">
          <RouterLink class="btn btn-primary" to="/download">Download</RouterLink>
          <RouterLink class="btn btn-quiet" to="/docs">Read the guide</RouterLink>
        </p>
      </div>
    </section>
  </div>
</template>
