<script setup lang="ts">
import { LogOut } from 'lucide-vue-next'

const supabase = useSupabaseClient()

async function logout() {
  await supabase.auth.signOut()
  await navigateTo('/login')
}
</script>

<template>
  <div class="min-h-screen">
    <header class="border-b border-gray-200 bg-white">
      <div class="mx-auto flex max-w-7xl items-center gap-3 px-6 py-4">
        <div
          class="flex h-10 w-10 items-center justify-center rounded-xl bg-amber-100 text-amber-800"
        >
          <span class="text-xl font-bold">S</span>
        </div>

        <div>
          <h1 class="font-semibold text-gray-900">San Sebastian Parish</h1>
          <p class="text-xs text-gray-500">Youth Ministry Attendance</p>
        </div>

        <NuxtLink
          to="/ministries"
          class="flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium text-gray-600 transition hover:bg-amber-50 hover:text-amber-800"
          active-class="bg-amber-50 text-amber-800"
        >
          <Building2 class="h-5 w-5" />
          Ministries
        </NuxtLink>

        <NuxtLink
          to="/members"
          class="flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium text-gray-600 transition hover:bg-amber-50 hover:text-amber-800"
          active-class="bg-amber-50 text-amber-800"
        >
          <Building2 class="h-5 w-5" />
          Members
        </NuxtLink>

        <NuxtLink
          to="/events"
          class="flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium text-gray-600 transition hover:bg-amber-50 hover:text-amber-800"
          active-class="bg-amber-50 text-amber-800"
        >
          <Building2 class="h-5 w-5" />
          Events
        </NuxtLink>

        <button
          @click="logout"
          class="ml-auto inline-flex items-center gap-2 rounded-lg border border-gray-200 px-3 py-2 text-sm font-medium text-gray-600 hover:bg-gray-50"
        >
          <LogOut class="h-4 w-4" />
          Sign out
        </button>
      </div>
    </header>

    <main class="mx-auto max-w-7xl px-6 py-8">
      <slot />
    </main>
  </div>
</template>
