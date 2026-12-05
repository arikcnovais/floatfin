<script setup lang="ts">
import PageHero from '../components/PageHero.vue'
import { faq, repos, site, workflows } from '../content'
</script>

<template>
  <div class="wrap">
    <PageHero
      eyebrow="About"
      title="A personal image, kept small on purpose"
      lede="Floatblue is one recipe set, one desktop, and changes that can be read in a sitting. It is built with BlueBuild on Universal Blue's Silverblue main, and it is not an official Fedora or Universal Blue project."
    />

    <section class="section">
      <div class="two-col">
        <div>
          <span class="eyebrow">How it is made</span>
          <h2 class="h-section">Recipes, not scripts</h2>
        </div>
        <div class="prose">
          <p>
            Every change to the desktop is a BlueBuild module under <code>recipes/features/</code>: a
            theme, an extension, a package group, a service. Nothing is patched into a Fedora package and
            nothing is installed by a shell script that has to run again on the next release.
          </p>
          <p>
            That constraint is why the image keeps working. The next Silverblue build brings its own
            packages, and Floatblue adds on top of them instead of holding them back.
          </p>
          <p>
            Images are built daily for fourteen recipes, validated on every pull request, split into
            content-based layers with chunkah, signed with cosign, and published to
            <code>{{ site.image }}</code>.
          </p>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">The code, in four repositories</h2>
        <p>The image stays a single build; the pieces it is made of live on their own so they can be reused.</p>
      </div>

      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Repository</th>
              <th>What it holds</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="repo in repos" :key="repo.name">
              <td><a :href="repo.url" rel="noopener noreferrer"><code>{{ repo.name }}</code></a></td>
              <td>{{ repo.what }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>

    <section class="section">
      <div class="two-col">
        <div>
          <span class="eyebrow">Automation</span>
          <h2 class="h-section">What runs on a push</h2>
        </div>
        <div>
          <ul class="prose" style="max-width: 40rem">
            <li v-for="job in workflows" :key="job">{{ job }}</li>
          </ul>
          <p style="margin-top: 1.1rem; font-size: 0.92rem">
            <a :href="site.actions" rel="noopener noreferrer">See the runs →</a>
          </p>
        </div>
      </div>
    </section>

    <section class="section">
      <div class="section-head">
        <h2 class="h-section">Questions people ask</h2>
      </div>

      <div class="grid grid-2">
        <article v-for="item in faq" :key="item.q" class="card card-flat">
          <h3>{{ item.q }}</h3>
          <p>{{ item.a }}</p>
        </article>
      </div>
    </section>

    <section class="section">
      <div class="two-col">
        <div>
          <span class="eyebrow">Credits</span>
          <h2 class="h-section">Standing on other people's work</h2>
        </div>
        <div class="prose">
          <p>
            The theme is <a href="https://github.com/daniruiz/flat-remix-gtk" rel="noopener noreferrer">Flat
            Remix</a> by Daniel Ruiz de Toledo, and the graphic wallpapers come from
            <a href="https://www.kali.org" rel="noopener noreferrer">Kali Linux</a>. The build system is
            <a href="https://blue-build.org" rel="noopener noreferrer">BlueBuild</a> on
            <a href="https://universal-blue.org" rel="noopener noreferrer">Universal Blue</a>, itself on
            <a href="https://fedoraproject.org/atomic-desktops/silverblue/" rel="noopener noreferrer">Fedora
            Silverblue</a>.
          </p>
          <p>
            The code in this project is Apache-2.0. The photographs shipped as wallpapers are under the
            licences recorded in the image's wallpaper directory.
          </p>
        </div>
      </div>
    </section>
  </div>
</template>
