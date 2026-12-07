<script setup lang="ts">
import {
  Users,
  CalendarDays,
  ClipboardCheck,
  Building2,
  ArrowUpRight,
  Church,
} from 'lucide-vue-next'

const stats = [
  {
    title: 'Total Members',
    value: '0',
    description: 'Registered youth members',
    icon: Users,
  },
  {
    title: 'Ministries',
    value: '0',
    description: 'Registered ministries',
    icon: Building2,
  },
  {
    title: 'Total Events',
    value: '0',
    description: 'Activities conducted',
    icon: CalendarDays,
  },
  {
    title: 'Attendance',
    value: '0',
    description: 'Recorded check-ins',
    icon: ClipboardCheck,
  },
]

const quickActions = [
  {
    title: 'Manage Members',
    description: 'Register and manage youth members.',
    href: '/members',
    icon: Users,
  },
  {
    title: 'Manage Ministries',
    description: 'Organize different youth ministries.',
    href: '/ministries',
    icon: Building2,
  },
  {
    title: 'Create Event',
    description: 'Schedule a youth ministry activity.',
    href: '/events',
    icon: CalendarDays,
  },
  {
    title: 'Attendance',
    description: 'Scan QR codes and manage attendance.',
    href: '/attendance',
    icon: ClipboardCheck,
  },
]
</script>

<template>
  <div class="space-y-8">
    <!-- Welcome -->
    <section>
      <div class="flex items-center gap-2 text-sm text-amber-700">
        <Church class="h-4 w-4" />
        <span>San Sebastian Parish</span>
      </div>

      <h1 class="mt-2 text-3xl font-bold tracking-tight text-gray-900">Youth Ministry Dashboard</h1>

      <p class="mt-2 text-gray-500">Welcome to the Digital Attendance Management System.</p>
    </section>

    <!-- Statistics -->
    <section class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
      <div
        v-for="stat in stats"
        :key="stat.title"
        class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm"
      >
        <div class="flex items-center justify-between">
          <p class="text-sm font-medium text-gray-500">
            {{ stat.title }}
          </p>

          <component :is="stat.icon" class="h-5 w-5 text-amber-600" />
        </div>

        <p class="mt-4 text-3xl font-bold text-gray-900">
          {{ stat.value }}
        </p>

        <p class="mt-1 text-xs text-gray-500">
          {{ stat.description }}
        </p>
      </div>
    </section>

    <!-- Quick Actions -->
    <section>
      <div class="mb-4">
        <h2 class="text-lg font-semibold text-gray-900">Quick Actions</h2>
        <p class="text-sm text-gray-500">Manage your youth ministry activities.</p>
      </div>

      <div class="grid gap-4 sm:grid-cols-2">
        <NuxtLink
          v-for="action in quickActions"
          :key="action.title"
          :to="action.href"
          class="group flex items-start gap-4 rounded-xl border border-gray-200 bg-white p-5 transition hover:border-amber-300 hover:shadow-sm"
        >
          <div class="rounded-lg bg-amber-50 p-3 text-amber-700">
            <component :is="action.icon" class="h-6 w-6" />
          </div>

          <div class="flex-1">
            <h3 class="font-semibold text-gray-900">
              {{ action.title }}
            </h3>

            <p class="mt-1 text-sm text-gray-500">
              {{ action.description }}
            </p>
          </div>

          <ArrowUpRight class="h-5 w-5 text-gray-400 transition group-hover:text-amber-600" />
        </NuxtLink>
      </div>
    </section>

    <!-- Getting Started -->
    <section class="rounded-xl border border-amber-200 bg-amber-50 p-6">
      <h2 class="font-semibold text-amber-900">Getting Started</h2>

      <p class="mt-2 text-sm leading-relaxed text-amber-800">
        Your attendance management system is ready for initial setup. Start by registering your
        ministries and youth members.
      </p>
    </section>
  </div>
</template>
