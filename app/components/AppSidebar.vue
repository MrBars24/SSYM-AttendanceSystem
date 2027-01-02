<!-- app/components/AppSidebar.vue -->
<script setup lang="ts">
import { LayoutDashboard, Building2, Users, Calendar, X } from 'lucide-vue-next'

const { isOpen, close } = useSidebar()

const navItems = [
  { name: 'Dashboard', to: '/', icon: LayoutDashboard },
  { name: 'Ministries', to: '/ministries', icon: Building2 },
  { name: 'Members', to: '/members', icon: Users },
  { name: 'Events', to: '/events', icon: Calendar },
]
</script>

<template>
  <!-- Mobile Backdrop -->
  <div 
    v-if="isOpen" 
    @click="close" 
    class="fixed inset-0 z-30 bg-black/50 md:hidden"
  />

  <!-- Sidebar Container -->
  <aside
    :class="[
      'fixed inset-y-0 left-0 z-40 flex w-64 flex-col border-r border-gray-200 bg-white transition-transform duration-200 ease-in-out md:static md:translate-x-0',
      isOpen ? 'translate-x-0' : '-translate-x-full'
    ]"
  >
    <!-- Parish Branding Header -->
    <div class="flex h-20 items-center justify-between border-b border-gray-200 px-6">
      <div class="flex items-center gap-3">
        <div class="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-yellow-600 text-white">
          <span class="text-xl font-bold">S</span>
        </div>
        <div>
          <h1 class="text-sm font-semibold text-gray-900">San Sebastian Parish</h1>
          <p class="text-xs text-gray-500">Youth Ministry Attendance</p>
        </div>
      </div>

      <!-- Mobile Close Button -->
      <button @click="close" class="rounded-lg p-1 text-gray-500 hover:bg-gray-100 md:hidden">
        <X class="h-5 w-5" />
      </button>
    </div>

    <!-- Navigation Links -->
    <nav class="flex-1 space-y-1 p-4 bg-sky-950">
      <NuxtLink
        v-for="item in navItems"
        :key="item.to"
        :to="item.to"
        @click="close"
        class="flex items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-medium text-white transition hover:bg-white/25 hover:text-white"
        active-class="bg-yellow-600 text-white"
      >
        <component :is="item.icon" class="h-5 w-5" />
        {{ item.name }}
      </NuxtLink>
    </nav>
  </aside>
</template>