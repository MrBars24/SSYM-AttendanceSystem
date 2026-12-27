<script setup lang="ts">
import { Building2, Plus, Pencil, Trash2, Search, X, Loader2, AlertCircle } from 'lucide-vue-next'

import type { Ministry } from '~/types/ministry'

definePageMeta({
  title: 'Ministry Management',
})

const { asyncFetch, createMinistry, updateMinistry, deleteMinistry } = useMinistries()

const supabase = useSupabaseClient()
const user = useSupabaseUser()

const { data: ministries, pending, error, refresh } = await useAsyncData('ministries', asyncFetch)

const canManage = computed(() => {
  return (
    globalRoles.value?.some((item) => ['super_admin', 'youth_admin'].includes(item.role)) ?? false
  )
})

const { data: globalRoles } = await useAsyncData('ministry-global-roles', async () => {
  const {
    data: { session },
  } = await supabase.auth.getSession()

  if (!session) return []

  const { data, error } = await supabase
    .from('user_roles')
    .select('role')
    .eq('user_id', session.user.id)

  if (error) throw error

  return data
})

const search = ref('')
const showForm = ref(false)
const showDeleteDialog = ref(false)
const saving = ref(false)
const deleting = ref(false)
const selectedMinistry = ref<Ministry | null>(null)
const errorMessage = ref('')
const successMessage = ref('')

const form = reactive({
  name: '',
  description: '',
})

const filteredMinistries = computed(() => {
  const query = search.value.toLowerCase().trim()

  if (!query) return ministries.value ?? []

  return (ministries.value ?? []).filter((ministry) =>
    `${ministry.name} ${ministry.description ?? ''}`.toLowerCase().includes(query),
  )
})

function openCreateForm() {
  selectedMinistry.value = null
  form.name = ''
  form.description = ''
  errorMessage.value = ''
  showForm.value = true
}

function openEditForm(ministry: Ministry) {
  selectedMinistry.value = ministry
  form.name = ministry.name
  form.description = ministry.description ?? ''
  errorMessage.value = ''
  showForm.value = true
}

async function saveMinistry() {
  if (saving.value) return

  if (!form.name.trim()) {
    errorMessage.value = 'Ministry name is required.'
    return
  }

  saving.value = true
  errorMessage.value = ''
  successMessage.value = ''

  try {
    if (selectedMinistry.value) {
      await updateMinistry(selectedMinistry.value.id, form)
      successMessage.value = 'Ministry updated successfully.'
    } else {
      await createMinistry(form)
      successMessage.value = 'Ministry created successfully.'
    }

    showForm.value = false
    await refresh()
  } catch (err: any) {
    console.error(err)
    errorMessage.value =
      err?.code === '23505'
        ? 'A ministry with this name already exists.'
        : err?.message || 'Unable to save ministry.'
  } finally {
    saving.value = false
  }
}

function openDeleteDialog(ministry: Ministry) {
  selectedMinistry.value = ministry
  errorMessage.value = ''
  showDeleteDialog.value = true
}

async function confirmDelete() {
  if (!selectedMinistry.value || deleting.value) return

  deleting.value = true
  errorMessage.value = ''

  try {
    await deleteMinistry(selectedMinistry.value.id)

    showDeleteDialog.value = false
    successMessage.value = 'Ministry deleted successfully.'
    selectedMinistry.value = null

    await refresh()
  } catch (err: any) {
    console.error(err)
    errorMessage.value = err?.message || 'Unable to delete ministry.'
  } finally {
    deleting.value = false
  }
}
</script>

<template>
  <div class="space-y-6">
    <!-- Page heading -->
    <div class="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
      <div>
        <div class="flex items-center gap-2 text-sm text-gray-500">
          <Building2 class="h-4 w-4" />
          Management
        </div>

        <h1 class="mt-2 text-2xl font-bold text-gray-900">Ministry Management</h1>

        <p class="mt-1 text-sm text-gray-500">
          Manage the different ministries of San Sebastian Parish Youth Ministry.
        </p>
      </div>

      <button
        v-if="canManage"
        @click="openCreateForm"
        class="inline-flex items-center justify-center gap-2 rounded-lg bg-amber-700 px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-amber-800"
      >
        <Plus class="h-4 w-4" />
        Add Ministry
      </button>
    </div>

    <!-- Notifications -->
    <div
      v-if="successMessage"
      class="rounded-lg border border-green-200 bg-green-50 px-4 py-3 text-sm text-green-700"
      role="status"
    >
      {{ successMessage }}
      <button class="ml-2 font-semibold" @click="successMessage = ''">Dismiss</button>
    </div>

    <!-- Search and count -->
    <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div class="relative w-full sm:max-w-sm">
        <Search class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />
        <input
          v-model="search"
          type="search"
          placeholder="Search ministries..."
          class="w-full rounded-lg border border-gray-300 bg-white py-2.5 pl-10 pr-4 text-sm outline-none focus:border-amber-500 focus:ring-2 focus:ring-amber-100"
        />
      </div>

      <p class="text-sm text-gray-500">{{ filteredMinistries.length }} ministries</p>
    </div>

    <!-- Loading -->
    <div
      v-if="pending"
      class="flex items-center justify-center rounded-xl border border-gray-200 bg-white py-16"
    >
      <Loader2 class="h-6 w-6 animate-spin text-amber-700" />
      <span class="ml-2 text-sm text-gray-500">Loading ministries...</span>
    </div>

    <!-- Fetch error -->
    <div
      v-else-if="error"
      class="rounded-xl border border-red-200 bg-red-50 p-5 text-sm text-red-700"
    >
      <AlertCircle class="mb-2 h-5 w-5" />

      <p class="font-semibold">Unable to load ministries.</p>

      <p class="mt-2">
        {{ error.message }}
      </p>
    </div>

    <!-- Ministry table -->
    <div
      v-else-if="filteredMinistries.length"
      class="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm"
    >
      <div class="overflow-x-auto">
        <table class="w-full text-left text-sm">
          <thead
            class="border-b border-gray-200 bg-gray-50 text-xs uppercase tracking-wide text-gray-500"
          >
            <tr>
              <th class="px-6 py-4 font-semibold">Ministry</th>
              <th class="px-6 py-4 font-semibold">Description</th>
              <th class="px-6 py-4 text-right font-semibold">Actions</th>
            </tr>
          </thead>

          <tbody class="divide-y divide-gray-100">
            <tr
              v-for="ministry in filteredMinistries"
              :key="ministry.id"
              class="transition hover:bg-gray-50"
            >
              <td class="px-6 py-4">
                <div class="flex items-center gap-3">
                  <div
                    class="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-amber-100 text-amber-800"
                  >
                    <Building2 class="h-5 w-5" />
                  </div>

                  <span class="font-semibold text-gray-900">
                    {{ ministry.name }}
                  </span>
                </div>
              </td>

              <td class="max-w-md px-6 py-4 text-gray-500">
                {{ ministry.description || 'No description provided.' }}
              </td>

              <td class="px-6 py-4">
                <div v-if="canManage" class="flex justify-end gap-2">
                  <button
                    @click="openEditForm(ministry)"
                    class="rounded-lg p-2 text-gray-500 transition hover:bg-amber-50 hover:text-amber-700"
                    title="Edit ministry"
                    aria-label="Edit ministry"
                  >
                    <Pencil class="h-4 w-4" />
                  </button>

                  <button
                    @click="openDeleteDialog(ministry)"
                    class="rounded-lg p-2 text-gray-500 transition hover:bg-red-50 hover:text-red-600"
                    title="Delete ministry"
                    aria-label="Delete ministry"
                  >
                    <Trash2 class="h-4 w-4" />
                  </button>
                </div>

                <span v-else class="block text-right text-xs text-gray-400"> View only </span>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Empty state -->
    <div
      v-else
      class="rounded-xl border border-dashed border-gray-300 bg-white px-6 py-16 text-center"
    >
      <Building2 class="mx-auto h-10 w-10 text-gray-300" />

      <h3 class="mt-4 font-semibold text-gray-900">No ministries found</h3>

      <p class="mt-1 text-sm text-gray-500">Try another search or add a new ministry.</p>
    </div>

    <!-- Create / Edit modal -->
    <div
      v-if="showForm"
      class="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-gray-900/50 p-4"
      @click.self="showForm = false"
    >
      <div class="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl">
        <div class="flex items-start justify-between">
          <div>
            <h2 class="text-lg font-bold text-gray-900">
              {{ selectedMinistry ? 'Edit Ministry' : 'Add Ministry' }}
            </h2>

            <p class="mt-1 text-sm text-gray-500">Enter the ministry information below.</p>
          </div>

          <button
            @click="showForm = false"
            class="rounded-lg p-2 text-gray-400 hover:bg-gray-100 hover:text-gray-700"
            aria-label="Close form"
          >
            <X class="h-5 w-5" />
          </button>
        </div>

        <form class="mt-6 space-y-5" @submit.prevent="saveMinistry">
          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700">
              Ministry Name <span class="text-red-500">*</span>
            </label>

            <input
              v-model="form.name"
              type="text"
              required
              maxlength="150"
              placeholder="e.g. Ministry of Altar Servers"
              class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm outline-none focus:border-amber-500 focus:ring-2 focus:ring-amber-100"
            />
          </div>

          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700"> Description </label>

            <textarea
              v-model="form.description"
              rows="4"
              maxlength="1000"
              placeholder="Describe the responsibilities of this ministry..."
              class="w-full resize-none rounded-lg border border-gray-300 px-3 py-2.5 text-sm outline-none focus:border-amber-500 focus:ring-2 focus:ring-amber-100"
            />
          </div>

          <div
            v-if="errorMessage"
            class="rounded-lg bg-red-50 px-3 py-2.5 text-sm text-red-700"
            role="alert"
          >
            {{ errorMessage }}
          </div>

          <div class="flex justify-end gap-3 border-t border-gray-100 pt-4">
            <button
              type="button"
              @click="showForm = false"
              class="rounded-lg border border-gray-300 px-4 py-2.5 text-sm font-medium text-gray-700 hover:bg-gray-50"
            >
              Cancel
            </button>

            <button
              type="submit"
              :disabled="saving"
              class="inline-flex items-center gap-2 rounded-lg bg-amber-700 px-4 py-2.5 text-sm font-semibold text-white hover:bg-amber-800 disabled:opacity-60"
            >
              <Loader2 v-if="saving" class="h-4 w-4 animate-spin" />
              {{ saving ? 'Saving...' : 'Save Ministry' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Delete confirmation modal -->
    <div
      v-if="showDeleteDialog"
      class="fixed inset-0 z-50 flex items-center justify-center bg-gray-900/50 p-4"
      @click.self="showDeleteDialog = false"
    >
      <div class="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
        <div
          class="flex h-12 w-12 items-center justify-center rounded-full bg-red-100 text-red-600"
        >
          <Trash2 class="h-6 w-6" />
        </div>

        <h2 class="mt-4 text-lg font-bold text-gray-900">Delete Ministry?</h2>

        <p class="mt-2 text-sm leading-relaxed text-gray-500">
          Are you sure you want to delete
          <strong class="text-gray-900">{{ selectedMinistry?.name }}</strong>? This action cannot be
          undone.
        </p>

        <div
          v-if="errorMessage"
          class="mt-4 rounded-lg bg-red-50 px-3 py-2.5 text-sm text-red-700"
          role="alert"
        >
          {{ errorMessage }}
        </div>

        <div class="mt-6 flex justify-end gap-3">
          <button
            @click="showDeleteDialog = false"
            class="rounded-lg border border-gray-300 px-4 py-2.5 text-sm font-medium text-gray-700 hover:bg-gray-50"
          >
            Cancel
          </button>

          <button
            @click="confirmDelete"
            :disabled="deleting"
            class="inline-flex items-center gap-2 rounded-lg bg-red-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-red-700 disabled:opacity-60"
          >
            <Loader2 v-if="deleting" class="h-4 w-4 animate-spin" />
            {{ deleting ? 'Deleting...' : 'Delete' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>
