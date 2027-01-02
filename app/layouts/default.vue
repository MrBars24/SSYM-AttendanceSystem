<script setup lang="ts">
import { LogOut, Menu  } from 'lucide-vue-next'

const supabase = useSupabaseClient()
const { toggle } = useSidebar()
const user = useSupabaseUser()

async function logout() {
  await supabase.auth.signOut()
  await navigateTo('/login')
}
</script>

<template>
  <div class="flex min-h-screen bg-gray-50">
    <!-- Left Sidebar -->
    <AppSidebar v-if="user"/>

    <!-- Right Content Area -->
    <div class="flex flex-1 flex-col min-w-0">
      <!-- Top Header -->
      <header class="border-b border-gray-200 bg-white "  v-if="user">
        <div class="flex h-20 items-center justify-between px-6">
          <!-- Mobile Sidebar Toggle Button -->
          <button
            @click="toggle"
            class="rounded-lg p-2 text-gray-600 hover:bg-gray-100 md:hidden">
            <Menu class="h-5 w-5" />
          </button>

          <!-- Sign Out Button -->
          <button
            v-if="user"
            @click="logout"
            class="ml-auto inline-flex items-center gap-2 rounded-lg border border-gray-200 px-3 py-2 text-sm font-medium text-gray-600 hover:bg-gray-50">
            <LogOut class="h-4 w-4" />
            Sign out
          </button>
        </div>
      </header>

      <!-- Main Page Content -->
      <main class="mx-auto w-full max-w-7xl flex-1 px-6 py-8">
        <slot />
      </main>
    </div>
  </div>
</template>