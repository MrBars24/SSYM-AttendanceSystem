<script setup lang="ts">
import type { EventForm, EventStatus, ParishEvent } from '~/types/event'

interface Ministry {
  id: string
  name: string
}

const supabase = useSupabaseClient()
const { fetchEvents, createEvent, updateEvent, deleteEvent } = useEvents()

const { data: events, refresh: refreshEvents } = await useAsyncData('parish-events', fetchEvents)

const { data: ministries } = await useAsyncData('event-ministries-list', async () => {
  const { data, error } = await supabase.from('ministries').select('id, name').order('name')

  if (error) throw error

  return data as Ministry[]
})

const search = ref('')
const statusFilter = ref('all')
const showModal = ref(false)
const editingEvent = ref<ParishEvent | null>(null)
const saving = ref(false)
const pageError = ref('')

const emptyForm = (): EventForm => ({
  title: '',
  description: '',
  venue: '',
  starts_at: '',
  ends_at: '',
  status: 'draft',
  ministry_ids: [],
})

const form = reactive<EventForm>(emptyForm())

const statuses: { value: EventStatus; label: string }[] = [
  { value: 'draft', label: 'Draft' },
  { value: 'published', label: 'Published' },
  { value: 'ongoing', label: 'Ongoing' },
  { value: 'completed', label: 'Completed' },
  { value: 'cancelled', label: 'Cancelled' },
]

const filteredEvents = computed(() => {
  const keyword = search.value.toLowerCase().trim()

  return (events.value ?? []).filter((event) => {
    const matchesSearch =
      !keyword ||
      event.title.toLowerCase().includes(keyword) ||
      (event.venue ?? '').toLowerCase().includes(keyword)

    const matchesStatus = statusFilter.value === 'all' || event.status === statusFilter.value

    return matchesSearch && matchesStatus
  })
})

const eventCounts = computed(() => {
  const list = events.value ?? []

  return {
    total: list.length,
    upcoming: list.filter((event) => event.status === 'published').length,
    ongoing: list.filter((event) => event.status === 'ongoing').length,
    completed: list.filter((event) => event.status === 'completed').length,
  }
})

const formatDate = (value: string) => {
  return new Date(value).toLocaleString('en-PH', {
    dateStyle: 'medium',
    timeStyle: 'short',
  })
}

const toLocalDateTime = (value: string) => {
  const date = new Date(value)
  const offset = date.getTimezoneOffset() * 60000

  return new Date(date.getTime() - offset).toISOString().slice(0, 16)
}

const statusClass = (status: EventStatus) => {
  const classes: Record<EventStatus, string> = {
    draft: 'bg-gray-100 text-gray-700',
    published: 'bg-blue-100 text-blue-700',
    ongoing: 'bg-green-100 text-green-700',
    completed: 'bg-purple-100 text-purple-700',
    cancelled: 'bg-red-100 text-red-700',
  }

  return classes[status]
}

const openCreateModal = () => {
  editingEvent.value = null
  Object.assign(form, emptyForm())
  pageError.value = ''
  showModal.value = true
}

const openEditModal = (event: ParishEvent) => {
  editingEvent.value = event

  Object.assign(form, {
    title: event.title,
    description: event.description ?? '',
    venue: event.venue ?? '',
    starts_at: toLocalDateTime(event.starts_at),
    ends_at: toLocalDateTime(event.ends_at),
    status: event.status,
    ministry_ids:
      event.event_ministries
        ?.map((item) => item.ministry?.id)
        .filter((id): id is string => Boolean(id)) ?? [],
  })

  pageError.value = ''
  showModal.value = true
}

const saveEvent = async () => {
  pageError.value = ''

  if (!form.title.trim()) {
    pageError.value = 'Please enter an event title.'
    return
  }

  if (!form.starts_at || !form.ends_at) {
    pageError.value = 'Please provide the event start and end dates.'
    return
  }

  if (new Date(form.ends_at).getTime() <= new Date(form.starts_at).getTime()) {
    pageError.value = 'The end date must be after the start date.'
    return
  }

  saving.value = true

  try {
    const payload: EventForm = {
      ...form,
      title: form.title.trim(),
      description: form.description.trim(),
      venue: form.venue.trim(),
    }

    if (editingEvent.value) {
      await updateEvent(editingEvent.value.id, payload)
    } else {
      await createEvent(payload)
    }

    showModal.value = false
    await refreshEvents()
  } catch (error) {
    pageError.value =
      error instanceof Error ? error.message : 'Something went wrong while saving the event.'
  } finally {
    saving.value = false
  }
}

const removeEvent = async (event: ParishEvent) => {
  const confirmed = window.confirm(`Are you sure you want to delete "${event.title}"?`)

  if (!confirmed) return

  pageError.value = ''

  try {
    await deleteEvent(event.id)
    await refreshEvents()
  } catch (error) {
    pageError.value = error instanceof Error ? error.message : 'Unable to delete this event.'
  }
}
</script>

<template>
  <div class="space-y-6">
    <!-- Page heading -->
    <div class="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Event Management</h1>
        <p class="mt-1 text-sm text-gray-500">Manage parish activities and ministry events.</p>
      </div>

      <button
        type="button"
        class="rounded-lg bg-blue-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-blue-700"
        @click="openCreateModal"
      >
        + Create Event
      </button>
    </div>

    <!-- Statistics -->
    <div class="grid grid-cols-2 gap-4 lg:grid-cols-4">
      <div class="rounded-xl border bg-white p-4">
        <p class="text-sm text-gray-500">Total Events</p>
        <p class="mt-2 text-2xl font-bold text-gray-900">
          {{ eventCounts.total }}
        </p>
      </div>

      <div class="rounded-xl border bg-white p-4">
        <p class="text-sm text-gray-500">Published</p>
        <p class="mt-2 text-2xl font-bold text-blue-600">
          {{ eventCounts.upcoming }}
        </p>
      </div>

      <div class="rounded-xl border bg-white p-4">
        <p class="text-sm text-gray-500">Ongoing</p>
        <p class="mt-2 text-2xl font-bold text-green-600">
          {{ eventCounts.ongoing }}
        </p>
      </div>

      <div class="rounded-xl border bg-white p-4">
        <p class="text-sm text-gray-500">Completed</p>
        <p class="mt-2 text-2xl font-bold text-purple-600">
          {{ eventCounts.completed }}
        </p>
      </div>
    </div>

    <!-- Error message -->
    <div v-if="pageError && !showModal" class="rounded-lg bg-red-50 p-3 text-sm text-red-700">
      {{ pageError }}
    </div>

    <!-- Filters -->
    <div class="flex flex-col gap-3 sm:flex-row">
      <input
        v-model="search"
        type="search"
        placeholder="Search events..."
        class="w-full rounded-lg border border-gray-300 px-4 py-2.5 text-sm outline-none focus:border-blue-500 sm:max-w-sm"
      />

      <select
        v-model="statusFilter"
        class="rounded-lg border border-gray-300 px-4 py-2.5 text-sm outline-none focus:border-blue-500"
      >
        <option value="all">All statuses</option>
        <option v-for="status in statuses" :key="status.value" :value="status.value">
          {{ status.label }}
        </option>
      </select>
    </div>

    <!-- Event table -->
    <div class="overflow-hidden rounded-xl border bg-white">
      <div class="overflow-x-auto">
        <table class="w-full text-left text-sm">
          <thead class="bg-gray-50 text-xs uppercase text-gray-500">
            <tr>
              <th class="px-5 py-4">Event</th>
              <th class="px-5 py-4">Schedule</th>
              <th class="px-5 py-4">Ministries</th>
              <th class="px-5 py-4">Status</th>
              <th class="px-5 py-4 text-right">Actions</th>
            </tr>
          </thead>

          <tbody class="divide-y divide-gray-100">
            <tr v-for="event in filteredEvents" :key="event.id" class="hover:bg-gray-50">
              <td class="px-5 py-4">
                <p class="font-semibold text-gray-900">
                  {{ event.title }}
                </p>
                <p class="mt-1 text-xs text-gray-500">
                  {{ event.venue || 'No venue specified' }}
                </p>
              </td>

              <td class="whitespace-nowrap px-5 py-4 text-gray-600">
                {{ formatDate(event.starts_at) }}
              </td>

              <td class="px-5 py-4">
                <div v-if="event.event_ministries?.length" class="flex flex-wrap gap-1">
                  <span
                    v-for="item in event.event_ministries"
                    :key="item.ministry?.id"
                    class="rounded-full bg-gray-100 px-2 py-1 text-xs text-gray-700"
                  >
                    {{ item.ministry?.name }}
                  </span>
                </div>

                <span v-else class="text-xs font-medium text-blue-600"> Parish-wide </span>
              </td>

              <td class="px-5 py-4">
                <span
                  class="rounded-full px-2.5 py-1 text-xs font-semibold capitalize"
                  :class="statusClass(event.status)"
                >
                  {{ event.status }}
                </span>
              </td>

              <td class="whitespace-nowrap px-5 py-4 text-right">
                <button
                  type="button"
                  class="mr-3 font-medium text-blue-600 hover:text-blue-800"
                  @click="openEditModal(event)"
                >
                  Edit
                </button>

                <button
                  type="button"
                  class="font-medium text-red-600 hover:text-red-800"
                  @click="removeEvent(event)"
                >
                  Delete
                </button>
              </td>
            </tr>

            <tr v-if="filteredEvents.length === 0">
              <td colspan="5" class="px-5 py-12 text-center text-gray-500">No events found.</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Create / Edit modal -->
    <div
      v-if="showModal"
      class="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-black/50 p-4"
      @click.self="showModal = false"
    >
      <div class="my-8 w-full max-w-2xl rounded-xl bg-white shadow-xl">
        <div class="flex items-center justify-between border-b px-6 py-4">
          <h2 class="text-lg font-bold text-gray-900">
            {{ editingEvent ? 'Edit Event' : 'Create Event' }}
          </h2>

          <button
            type="button"
            class="text-2xl text-gray-400 hover:text-gray-700"
            @click="showModal = false"
          >
            &times;
          </button>
        </div>

        <form class="space-y-5 p-6" @submit.prevent="saveEvent">
          <div>
            <label class="mb-1 block text-sm font-medium text-gray-700"> Event Title * </label>
            <input
              v-model="form.title"
              type="text"
              required
              placeholder="e.g. Youth Ministry General Assembly"
              class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm focus:border-blue-500 focus:outline-none"
            />
          </div>

          <div>
            <label class="mb-1 block text-sm font-medium text-gray-700"> Description </label>
            <textarea
              v-model="form.description"
              rows="3"
              placeholder="Enter event details..."
              class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm focus:border-blue-500 focus:outline-none"
            />
          </div>

          <div>
            <label class="mb-1 block text-sm font-medium text-gray-700"> Venue </label>
            <input
              v-model="form.venue"
              type="text"
              placeholder="e.g. San Sebastian Parish Hall"
              class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm focus:border-blue-500 focus:outline-none"
            />
          </div>

          <div class="grid gap-4 sm:grid-cols-2">
            <div>
              <label class="mb-1 block text-sm font-medium text-gray-700">
                Start Date & Time *
              </label>
              <input
                v-model="form.starts_at"
                type="datetime-local"
                required
                class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm focus:border-blue-500 focus:outline-none"
              />
            </div>

            <div>
              <label class="mb-1 block text-sm font-medium text-gray-700">
                End Date & Time *
              </label>
              <input
                v-model="form.ends_at"
                type="datetime-local"
                required
                class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm focus:border-blue-500 focus:outline-none"
              />
            </div>
          </div>

          <div>
            <label class="mb-1 block text-sm font-medium text-gray-700"> Event Status </label>
            <select
              v-model="form.status"
              class="w-full rounded-lg border border-gray-300 px-3 py-2.5 text-sm focus:border-blue-500 focus:outline-none"
            >
              <option v-for="status in statuses" :key="status.value" :value="status.value">
                {{ status.label }}
              </option>
            </select>
          </div>

          <div>
            <label class="mb-2 block text-sm font-medium text-gray-700"> Assign Ministries </label>

            <p class="mb-3 text-xs text-gray-500">
              Leave all unchecked if this is a parish-wide event.
            </p>

            <div
              v-if="ministries?.length"
              class="grid gap-3 rounded-lg border border-gray-200 p-4 sm:grid-cols-2"
            >
              <label
                v-for="ministry in ministries"
                :key="ministry.id"
                class="flex cursor-pointer items-center gap-2 text-sm text-gray-700"
              >
                <input
                  v-model="form.ministry_ids"
                  type="checkbox"
                  :value="ministry.id"
                  class="rounded border-gray-300 text-blue-600 focus:ring-blue-500"
                />
                {{ ministry.name }}
              </label>
            </div>

            <p v-else class="text-sm text-gray-500">No ministries available.</p>
          </div>

          <div v-if="pageError" class="rounded-lg bg-red-50 p-3 text-sm text-red-700">
            {{ pageError }}
          </div>

          <div class="flex justify-end gap-3 border-t pt-4">
            <button
              type="button"
              class="rounded-lg border border-gray-300 px-4 py-2.5 text-sm font-medium text-gray-700 hover:bg-gray-50"
              @click="showModal = false"
            >
              Cancel
            </button>

            <button
              type="submit"
              :disabled="saving"
              class="rounded-lg bg-blue-600 px-5 py-2.5 text-sm font-semibold text-white hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-50"
            >
              {{ saving ? 'Saving...' : editingEvent ? 'Update Event' : 'Create Event' }}
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>
