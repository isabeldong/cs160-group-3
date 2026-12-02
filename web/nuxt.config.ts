// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: '2025-07-15',
  devtools: { enabled: true },
  modules: ['@nuxt/ui'],

  // The app is fully client-side (auth session lives in the browser, data comes from
  // Supabase under row-level security). Server routes in server/ still deploy as
  // Vercel functions.
  ssr: false,

  css: ['~/assets/css/main.css', 'leaflet/dist/leaflet.css'],

  // Bundle the icons we use so they render offline and without the Iconify API.
  icon: { clientBundle: { scan: true } },

  // Light theme only: warm browns on cream.
  colorMode: { preference: 'light', fallback: 'light' },

  fonts: {
    families: [
      { name: 'Newsreader', provider: 'google', weights: [400, 500, 600], styles: ['normal', 'italic'] },
      { name: 'Figtree', provider: 'google', weights: [400, 500, 600, 700] },
    ],
  },

  components: [{ path: '~/components', pathPrefix: false }],

  runtimeConfig: {
    // Server-only, read at runtime. Set OPENROUTER_API_KEY (or NUXT_OPENROUTER_API_KEY) in Vercel
    // to turn on AI drafting of instructions; without it the app uses the rules-based drafter.
    // OPENROUTER_MODEL (or NUXT_OPENROUTER_MODEL) picks the model; default anthropic/claude-opus-5.5.
    openrouterApiKey: '',
    openrouterModel: '',
    public: {
      // Publishable keys, safe in the browser: row-level security protects the data.
      // Override with NUXT_PUBLIC_SUPABASE_URL / NUXT_PUBLIC_SUPABASE_KEY.
      supabaseUrl: 'https://ieimbjeewtisktomsuws.supabase.co',
      supabaseKey: 'sb_publishable_X0ryeCz7Dms_A1sfzVrnAg_km9oDlWa',
    },
  },

  app: {
    head: {
      title: 'Meals on Wheels Helper',
      htmlAttrs: { lang: 'en' },
      meta: [
        { name: 'viewport', content: 'width=device-width, initial-scale=1, viewport-fit=cover' },
        { name: 'description', content: 'Current instructions for every stop. Covered routes for every day.' },
        { name: 'theme-color', content: '#FAF2EF' },
        { name: 'apple-mobile-web-app-capable', content: 'yes' },
        { name: 'mobile-web-app-capable', content: 'yes' },
        { name: 'apple-mobile-web-app-status-bar-style', content: 'default' },
        { name: 'apple-mobile-web-app-title', content: 'Meals Helper' },
      ],
      link: [
        { rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg' },
        { rel: 'icon', type: 'image/png', sizes: '48x48', href: '/favicon.png' },
        { rel: 'apple-touch-icon', href: '/apple-touch-icon.png' },
        { rel: 'manifest', href: '/manifest.webmanifest' },
      ],
    },
  },

  typescript: { strict: true },
})
