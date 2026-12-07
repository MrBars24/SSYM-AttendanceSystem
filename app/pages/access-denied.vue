<script setup lang="ts">
import { ShieldAlert } from 'lucide-vue-next'
</script>

<template>
  <main class="flex min-h-screen items-center justify-center bg-gray-50 px-4">
    <div class="max-w-md text-center">
      <ShieldAlert class="mx-auto h-14 w-14 text-amber-600" />

      <h1 class="mt-5 text-2xl font-bold text-gray-900">Access Restricted</h1>

      <p class="mt-3 text-sm leading-relaxed text-gray-500">
        Your account does not currently have permission to access this application. Please contact
        the Youth Ministry administrator.
      </p>

      <NuxtLink
        to="/login"
        class="mt-6 inline-flex rounded-lg bg-amber-700 px-5 py-2.5 text-sm font-semibold text-white hover:bg-amber-800"
      >
        Return to Login
      </NuxtLink>
    </div>
  </main>
</template>
