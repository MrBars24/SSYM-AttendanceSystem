// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: "2025-07-15",
  devtools: { enabled: true },
  modules: ["@nuxtjs/tailwindcss", "@nuxtjs/supabase"],

  css: ["~/assets/css/tailwind.css"],

  supabase: {
    redirect: false,
    types: '~/types/database.types.ts',
  },

  typescript: {
    strict: true,
  },

  app: {
    head: {
      title: "SSP Youth Ministry | Attendance",
      meta: [
        {
          name: "description",
          content:
            "Digital Attendance System of San Sebastian Parish Youth Ministry",
        },
      ],
    },
  },
});
