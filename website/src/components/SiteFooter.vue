<script setup lang="ts">
import { site } from '../content'

const asset = (file: string) => `${import.meta.env.BASE_URL}img/${file}`
</script>

<template>
  <footer class="site-footer">
    <div class="wrap footer-grid">
      <div class="footer-brand">
        <img :src="asset('floatblue.png')" alt="" width="40" height="40" style="border-radius: 50%">
        <p>
          A personal project, not a distribution. Built on Fedora, Universal Blue and BlueBuild.
        </p>
      </div>

      <div>
        <h2>Project</h2>
        <ul>
          <li><RouterLink to="/inside">What’s inside</RouterLink></li>
          <li><RouterLink to="/download">Download</RouterLink></li>
          <li><RouterLink to="/docs">User guide</RouterLink></li>
          <li><RouterLink to="/about">About and source</RouterLink></li>
        </ul>
      </div>

      <div>
        <h2>Elsewhere</h2>
        <ul>
          <li><a :href="site.repo" rel="noopener noreferrer">Source</a></li>
          <li><a :href="site.releases" rel="noopener noreferrer">Releases</a></li>
          <li><a :href="site.issues" rel="noopener noreferrer">Issues</a></li>
          <li><a :href="site.docs" rel="noopener noreferrer">Full guide on GitHub</a></li>
        </ul>
      </div>

      <div>
        <h2>Built on</h2>
        <ul>
          <li><a href="https://fedoraproject.org" rel="noopener noreferrer">Fedora</a></li>
          <li><a href="https://universal-blue.org" rel="noopener noreferrer">Universal Blue</a></li>
          <li><a href="https://blue-build.org" rel="noopener noreferrer">BlueBuild</a></li>
          <li><a href="https://www.gnome.org" rel="noopener noreferrer">GNOME</a></li>
        </ul>
      </div>
    </div>

    <div class="wrap footer-base">
      <span>Static files, no tracker, no cookie.</span>
      <span>Not affiliated with Fedora, Universal Blue or the GNOME Foundation.</span>
    </div>
  </footer>
</template>
