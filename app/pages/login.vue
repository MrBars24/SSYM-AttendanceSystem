<script setup lang="ts">
import { Church, LockKeyhole, Mail } from 'lucide-vue-next'

definePageMeta({
  layout: false,
})

const supabase = useSupabaseClient()
const user = useSupabaseUser()

const email = ref('')
const password = ref('')
const loading = ref(false)
const errorMessage = ref('')

if (user.value) {
  await navigateTo('/')
}

async function login() {
  if (loading.value) return

  loading.value = true
  errorMessage.value = ''

  try {
    const { data, error } = await supabase.auth.signInWithPassword({
      email: email.value.trim(),
      password: password.value,
    })

    if (error || !data.session) {
      errorMessage.value = 'Invalid email or password.'
      return
    }

    await navigateTo('/', { replace: true })
  } catch (error) {
    console.error('Login error:', error)
    errorMessage.value = 'Something went wrong. Please try again.'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <main class="flex min-h-screen items-center justify-center bg-gray-50 px-4 py-12">
    <div class="w-full max-w-md">
      <div class="rounded-2xl border border-gray-200 bg-white p-8 shadow-sm">
        <div class="mb-8 text-center">
          <div
            class="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-amber-100 text-amber-800"
          >
            <Church class="h-7 w-7" />
          </div>

          <h1 class="mt-5 text-xl font-bold text-gray-900">San Sebastian Parish</h1>

          <p class="mt-1 text-sm text-gray-500">Youth Ministry Attendance System</p>
        </div>

        <div class="mb-6">
          <h2 class="text-lg font-semibold text-gray-900">Welcome back</h2>

          <p class="mt-1 text-sm text-gray-500">Sign in to access your administrator account.</p>
        </div>

        <form class="space-y-5" @submit.prevent="login">
          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700"> Email address </label>

            <div class="relative">
              <Mail class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />

              <input
                v-model="email"
                type="email"
                autocomplete="username"
                required
                placeholder="admin@example.com"
                class="w-full rounded-lg border border-gray-300 py-2.5 pl-10 pr-3 text-sm outline-none transition focus:border-amber-500 focus:ring-2 focus:ring-amber-100"
              />
            </div>
          </div>

          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700"> Password </label>

            <div class="relative">
              <LockKeyhole class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />

              <input
                v-model="password"
                type="password"
                autocomplete="current-password"
                required
                placeholder="Enter your password"
                class="w-full rounded-lg border border-gray-300 py-2.5 pl-10 pr-3 text-sm outline-none transition focus:border-amber-500 focus:ring-2 focus:ring-amber-100"
              />
            </div>
          </div>

          <div
            v-if="errorMessage"
            class="rounded-lg bg-red-50 p-3 text-sm text-red-700"
            role="alert"
          >
            {{ errorMessage }}
          </div>

          <button
            type="submit"
            :disabled="loading"
            class="flex w-full items-center justify-center rounded-lg bg-amber-700 px-4 py-3 text-sm font-semibold text-white transition hover:bg-amber-800 disabled:cursor-not-allowed disabled:opacity-60"
          >
            {{ loading ? 'Signing in...' : 'Sign in' }}
          </button>
        </form>

        <p class="mt-6 text-center text-xs text-gray-400">Authorized personnel only.</p>
      </div>

      <p class="mt-6 text-center text-xs text-gray-400">
        © {{ new Date().getFullYear() }} San Sebastian Parish Youth Ministry
      </p>
    </div>
  </main>
</template>
