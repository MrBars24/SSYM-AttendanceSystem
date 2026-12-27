
export type EventStatus =
  | 'draft'
  | 'published'
  | 'ongoing'
  | 'completed'
  | 'cancelled'

export interface EventMinistry {
  ministry: {
    id: string
    name: string
  } | null
}

export interface ParishEvent {
  id: string
  title: string
  description: string | null
  venue: string | null
  starts_at: string
  ends_at: string
  status: EventStatus
  created_by: string | null
  created_at: string
  updated_at: string
  event_ministries?: EventMinistry[]
}

export interface EventForm {
  title: string
  description: string
  venue: string
  starts_at: string
  ends_at: string
  status: EventStatus
  ministry_ids: string[]
}
