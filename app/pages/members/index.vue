<script setup lang="ts">
import { Users, Plus, Search, Pencil, UserCheck, UserX, X, Loader2, QrCode } from 'lucide-vue-next'

import type { Member, MemberForm } from '~/types/member'

definePageMeta({
  title: 'Member Management',
})

const { fetchMembers, createMember, updateMember, updateMemberStatus } = useMembers()

const supabase = useSupabaseClient()

const { data: members, pending, error, refresh } = await useAsyncData('members', fetchMembers)

const { data: ministries } = await useAsyncData('member-form-ministries', async () => {
  const { data, error } = await supabase.from('ministries').select('id, name').order('name')

  if (error) throw error
  return data
})

const search = ref('')
const ministryFilter = ref('')
const statusFilter = ref('all')

const showForm = ref(false)
const saving = ref(false)
const updatingStatus = ref<string | null>(null)
const selectedMember = ref<Member | null>(null)
const errorMessage = ref('')
const successMessage = ref('')

const showQrModal = ref(false)
const qrMember = ref<Member | null>(null)

const form = reactive<MemberForm>({
  first_name: '',
  last_name: '',
  email: '',
  contact_number: '',
  ministry_ids: [],
})

const filteredMembers = computed(() => {
  return (members.value ?? []).filter((member) => {
    const fullName = `${member.first_name} ${member.last_name}`.toLowerCase()

    const matchesSearch =
      !search.value ||
      fullName.includes(search.value.toLowerCase()) ||
      member.member_code.toLowerCase().includes(search.value.toLowerCase())

    const matchesMinistry =
      !ministryFilter.value ||
      member.member_ministries?.some(
        (assignment) => assignment.ministry?.id === ministryFilter.value,
      )

    const matchesStatus =
      statusFilter.value === 'all' ||
      (statusFilter.value === 'active' && member.is_active) ||
      (statusFilter.value === 'inactive' && !member.is_active)

    return matchesSearch && matchesMinistry && matchesStatus
  })
})

const activeCount = computed(() => (members.value ?? []).filter((m) => m.is_active).length)

const inactiveCount = computed(() => (members.value ?? []).filter((m) => !m.is_active).length)

function resetForm() {
  form.first_name = ''
  form.last_name = ''
  form.email = ''
  form.contact_number = ''
  form.ministry_ids = []
}

function openCreateForm() {
  selectedMember.value = null
  resetForm()
  errorMessage.value = ''
  showForm.value = true
}

function openEditForm(member: Member) {
  selectedMember.value = member

  form.first_name = member.first_name
  form.last_name = member.last_name
  form.email = member.email ?? ''
  form.contact_number = member.contact_number ?? ''

  form.ministry_ids =
    member.member_ministries
      ?.map((item) => item.ministry?.id)
      .filter((id): id is string => Boolean(id)) ?? []

  errorMessage.value = ''
  showForm.value = true
}

async function saveMember() {
  if (saving.value) return

  if (!form.first_name.trim() || !form.last_name.trim()) {
    errorMessage.value = 'First name and last name are required.'
    return
  }

  saving.value = true
  errorMessage.value = ''
  successMessage.value = ''

  try {
    if (selectedMember.value) {
      await updateMember(selectedMember.value.id, form)
      successMessage.value = 'Member updated successfully.'
    } else {
      await createMember(form)
      successMessage.value = 'Member registered successfully.'
    }

    showForm.value = false
    await refresh()
  } catch (err: any) {
    console.error('Member save error:', err)
    errorMessage.value =
      err?.code === '23505'
        ? 'A duplicate member record or assignment already exists.'
        : err?.message || 'Unable to save member.'
  } finally {
    saving.value = false
  }
}

async function toggleStatus(member: Member) {
  const nextStatus = !member.is_active

  if (
    !confirm(`${nextStatus ? 'Activate' : 'Deactivate'} ${member.first_name} ${member.last_name}?`)
  )
    return

  updatingStatus.value = member.id

  try {
    await updateMemberStatus(member.id, nextStatus)
    successMessage.value = `Member ${nextStatus ? 'activated' : 'deactivated'} successfully.`
    await refresh()
  } catch (err: any) {
    console.error(err)
    errorMessage.value = err?.message || 'Unable to update member status.'
  } finally {
    updatingStatus.value = null
  }
}



function openQrModal(member: Member) {
  qrMember.value = member
  showQrModal.value = true
}


</script>

<template>
  <div class="space-y-6">
    <!-- Heading -->
    <div class="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
      <div>
        <div class="flex items-center gap-2 text-sm text-gray-500">
          <Users class="h-4 w-4" />
          Management
        </div>

        <h1 class="mt-2 text-2xl font-bold text-gray-900">Member Management</h1>

        <p class="mt-1 text-sm text-gray-500">
          Manage registered members of San Sebastian Parish Youth Ministry.
        </p>
      </div>

      <button
        @click="openCreateForm"
        class="inline-flex items-center justify-center gap-2 rounded-lg bg-amber-700 px-4 py-2.5 text-sm font-semibold text-white hover:bg-amber-800"
      >
        <Plus class="h-4 w-4" />
        Register Member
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

    <div
      v-if="errorMessage && !showForm"
      class="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700"
      role="alert"
    >
      {{ errorMessage }}
    </div>

    <!-- Statistics -->
    <div class="grid grid-cols-1 gap-4 sm:grid-cols-3">
      <div class="rounded-xl border border-gray-200 bg-white p-5">
        <p class="text-sm text-gray-500">Total Members</p>
        <p class="mt-2 text-2xl font-bold text-gray-900">
          {{ members?.length ?? 0 }}
        </p>
      </div>

      <div class="rounded-xl border border-gray-200 bg-white p-5">
        <p class="text-sm text-gray-500">Active Members</p>
        <p class="mt-2 text-2xl font-bold text-green-700">
          {{ activeCount }}
        </p>
      </div>

      <div class="rounded-xl border border-gray-200 bg-white p-5">
        <p class="text-sm text-gray-500">Inactive Members</p>
        <p class="mt-2 text-2xl font-bold text-gray-500">
          {{ inactiveCount }}
        </p>
      </div>
    </div>

    <!-- Filters -->
    <div class="flex flex-col gap-3 lg:flex-row">
      <div class="relative flex-1">
        <Search class="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />
        <input
          v-model="search"
          type="search"
          placeholder="Search name or member code..."
          class="w-full rounded-lg border border-gray-300 bg-white py-2.5 pl-10 pr-4 text-sm outline-none focus:border-amber-500 focus:ring-2 focus:ring-amber-100"
        />
      </div>

      <select
        v-model="ministryFilter"
        class="rounded-lg border border-gray-300 bg-white px-3 py-2.5 text-sm outline-none focus:border-amber-500"
      >
        <option value="">All Ministries</option>
        <option v-for="ministry in ministries ?? []" :key="ministry.id" :value="ministry.id">
          {{ ministry.name }}
        </option>
      </select>

      <select
        v-model="statusFilter"
        class="rounded-lg border border-gray-300 bg-white px-3 py-2.5 text-sm outline-none focus:border-amber-500"
      >
        <option value="all">All Statuses</option>
        <option value="active">Active</option>
        <option value="inactive">Inactive</option>
      </select>
    </div>

    <!-- Loading -->
    <div
      v-if="pending"
      class="rounded-xl border border-gray-200 bg-white py-16 text-center text-sm text-gray-500"
    >
      <Loader2 class="mx-auto mb-2 h-6 w-6 animate-spin text-amber-700" />
      Loading members...
    </div>

    <!-- Fetch error -->
    <div
      v-else-if="error"
      class="rounded-xl border border-red-200 bg-red-50 p-5 text-sm text-red-700"
    >
      Unable to load members: {{ error.message }}
    </div>

    <!-- Table -->
    <div v-else class="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm">
      <div class="overflow-x-auto">
        <table class="w-full text-left text-sm">
          <thead
            class="border-b border-gray-200 bg-gray-50 text-xs uppercase tracking-wide text-gray-500"
          >
            <tr>
              <th class="px-5 py-4">Member</th>
              <th class="px-5 py-4">Member Code</th>
              <th class="px-5 py-4">Ministries</th>
              <th class="px-5 py-4">Status</th>
              <th class="px-5 py-4">QR Pass</th>
              <th class="px-5 py-4 text-right">Actions</th>
            </tr>
          </thead>

          <tbody class="divide-y divide-gray-100">
            <tr v-for="member in filteredMembers" :key="member.id" class="hover:bg-gray-50">
              <td class="px-5 py-4">
                <p class="font-semibold text-gray-900">
                  {{ member.first_name }} {{ member.last_name }}
                </p>
                <p class="mt-1 text-xs text-gray-500">
                  {{ member.email || member.contact_number || 'No contact information' }}
                </p>
              </td>

              <td class="px-5 py-4 font-mono text-xs text-gray-600">
                {{ member.member_code }}
              </td>

              <td class="px-5 py-4">
                <div class="flex max-w-xs flex-wrap gap-1.5">
                  <span
                    v-for="assignment in member.member_ministries ?? []"
                    :key="assignment.ministry?.id"
                    class="rounded-full bg-amber-50 px-2.5 py-1 text-xs text-amber-800"
                  >
                    {{ assignment.ministry?.name }}
                  </span>

                  <span v-if="!member.member_ministries?.length" class="text-xs text-gray-400">
                    Not assigned
                  </span>
                </div>
              </td>

              <td class="px-5 py-4">
                <span
                  :class="
                    member.is_active ? 'bg-green-50 text-green-700' : 'bg-gray-100 text-gray-500'
                  "
                  class="rounded-full px-2.5 py-1 text-xs font-medium"
                >
                  {{ member.is_active ? 'Active' : 'Inactive' }}
                </span>
              </td>

              <td class="px-5 py-4">
                <button
                  @click="openQrModal(member)"
                  class="rounded-lg p-2 text-gray-500 hover:bg-amber-50 hover:text-amber-700"
                  title="View member QR"
                >
                  <QrCode class="h-5 w-5" />
                </button>
              </td>

              <td class="px-5 py-4">
                <div class="flex justify-end gap-1">
                  <button
                    @click="openEditForm(member)"
                    class="rounded-lg p-2 text-gray-500 hover:bg-amber-50 hover:text-amber-700"
                    title="Edit member"
                  >
                    <Pencil class="h-4 w-4" />
                  </button>

                  <button
                    @click="toggleStatus(member)"
                    :disabled="updatingStatus === member.id"
                    class="rounded-lg p-2 text-gray-500 hover:bg-gray-100 hover:text-gray-800 disabled:opacity-50"
                    :title="member.is_active ? 'Deactivate member' : 'Activate member'"
                  >
                    <Loader2 v-if="updatingStatus === member.id" class="h-4 w-4 animate-spin" />
                    <UserX v-else-if="member.is_active" class="h-4 w-4" />
                    <UserCheck v-else class="h-4 w-4" />
                  </button>
                </div>
              </td>
            </tr>

            <tr v-if="filteredMembers.length === 0">
              <td colspan="5" class="px-5 py-16 text-center">
                <Users class="mx-auto h-10 w-10 text-gray-300" />
                <p class="mt-3 font-medium text-gray-900">No members found</p>
                <p class="mt-1 text-sm text-gray-500">
                  Register a member or adjust your search filters.
                </p>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- QR Pass Modal -->
    <div
      v-if="showQrModal"
      class="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-gray-950/60 p-4"
      @click.self="showQrModal = false">
      <section
        class="relative my-auto w-full max-w-sm rounded-2xl bg-white p-6 text-center shadow-2xl"
        role="dialog"
        aria-modal="true"
        aria-labelledby="qr-modal-title">
        <button
          type="button"
          class="absolute right-3 top-3 rounded-lg p-2 text-gray-400 transition hover:bg-gray-100 hover:text-gray-700"
          aria-label="Close QR modal"
          @click="showQrModal = false">
          <X class="h-5 w-5" />
        </button>

        <div
          class="mx-auto flex h-12 w-12 items-center justify-center rounded-xl bg-amber-100 text-amber-800">
          <QrCode class="h-6 w-6" />
        </div>

        <h2 id="qr-modal-title" class="mt-4 text-lg font-bold text-gray-900">Member QR Pass</h2>

        <p class="mt-1 text-sm text-gray-500">Present this code to an attendance officer.</p>

        <div
          class="mx-auto mt-5 flex h-64 w-64 max-w-full items-center justify-center rounded-xl border border-dashed border-gray-300 bg-gray-50 text-sm text-gray-400"
        >
          QR preview will appear here
        </div>
        <p v-if="qrMember" class="mt-4 text-center font-semibold text-gray-900">
          {{ qrMember.first_name }} {{ qrMember.last_name }}
        </p>

        <p v-if="qrMember" class="mt-1 text-center font-mono text-sm text-gray-500">
          {{ qrMember.member_code }}
        </p>
      </section>
    </div>

    <!-- Registration / Edit modal -->
    <div
      v-if="showForm"
      class="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-gray-900/50 p-4"
      @click.self="showForm = false"
    >
      <div class="my-auto w-full max-w-xl rounded-2xl bg-white p-6 shadow-xl">
        <div class="flex items-start justify-between">
          <div>
            <h2 class="text-lg font-bold text-gray-900">
              {{ selectedMember ? 'Edit Member' : 'Register Member' }}
            </h2>
            <p class="mt-1 text-sm text-gray-500">
              Provide the member's information and ministry assignments.
            </p>
          </div>

          <button
            @click="showForm = false"
            class="rounded-lg p-2 text-gray-400 hover:bg-gray-100"
            aria-label="Close form"
          >
            <X class="h-5 w-5" />
          </button>
        </div>

        <form class="mt-6 space-y-4" @submit.prevent="saveMember">
          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label class="mb-2 block text-sm font-medium text-gray-700"> First Name * </label>
              <input
                v-model="form.first_name"
                required
                maxlength="100"
                class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm outline-none focus:border-amber-500"
                placeholder="First name"
              />
            </div>

            <div>
              <label class="mb-2 block text-sm font-medium text-gray-700"> Last Name * </label>
              <input
                v-model="form.last_name"
                required
                maxlength="100"
                class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm outline-none focus:border-amber-500"
                placeholder="Last name"
              />
            </div>
          </div>

          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700"> Email Address </label>
            <input
              v-model="form.email"
              type="email"
              maxlength="255"
              class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm outline-none focus:border-amber-500"
              placeholder="member@example.com"
            />
          </div>

          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700"> Contact Number </label>
            <input
              v-model="form.contact_number"
              type="tel"
              maxlength="30"
              class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm outline-none focus:border-amber-500"
              placeholder="09XXXXXXXXX"
            />
          </div>

          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700">
              Ministry Assignments
            </label>

            <div
              v-if="ministries?.length"
              class="grid grid-cols-1 gap-2 rounded-lg border border-gray-200 p-3 sm:grid-cols-2"
            >
              <label
                v-for="ministry in ministries"
                :key="ministry.id"
                class="flex items-start gap-2 rounded-md p-2 text-sm text-gray-700 hover:bg-gray-50"
              >
                <input
                  v-model="form.ministry_ids"
                  type="checkbox"
                  :value="ministry.id"
                  class="mt-0.5 rounded border-gray-300 text-amber-700 focus:ring-amber-500"
                />
                {{ ministry.name }}
              </label>
            </div>

            <p v-else class="text-sm text-gray-500">No ministries available.</p>

            <p class="mt-2 text-xs text-gray-400">A member may belong to more than one ministry.</p>
          </div>

          <div
            v-if="errorMessage"
            class="rounded-lg bg-red-50 p-3 text-sm text-red-700"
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
              {{ saving ? 'Saving...' : 'Save Member' }}
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>
