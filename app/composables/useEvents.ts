
import type { EventForm, ParishEvent } from '~/types/event'

export const useEvents = () => {
  const supabase = useSupabaseClient()

  const fetchEvents = async () => {
    const { data, error } = await supabase
      .from('events')
      .select(`
        *,
        event_ministries (
          ministry:ministries ( id, name )
        )
      `)
      .order('starts_at', { ascending: false })

    if (error) throw error

    return data as ParishEvent[]
  }

  const createEvent = async (form: EventForm) => {
    const { ministry_ids, ...eventData } = form

    const { data: { user }, error: userError } =
      await supabase.auth.getUser()

    if (userError) throw userError
    if (!user) throw new Error('You must be logged in.')

    const { data: event, error } = await supabase
      .from('events')
      .insert({
        ...eventData,
        starts_at: new Date(form.starts_at).toISOString(),
        ends_at: new Date(form.ends_at).toISOString(),
        created_by: user.id,
      })
      .select()
      .single()

    if (error) throw error

    if (ministry_ids.length > 0) {
      const { error: assignmentError } = await supabase
        .from('event_ministries')
        .insert(
          ministry_ids.map((ministry_id) => ({
            event_id: event.id,
            ministry_id,
          })),
        )

      if (assignmentError) throw assignmentError
    }

    return event
  }

  const updateEvent = async (
    id: string,
    form: EventForm,
  ) => {
    const { ministry_ids, ...eventData } = form

    const { data: event, error } = await supabase
      .from('events')
      .update({
        ...eventData,
        starts_at: new Date(form.starts_at).toISOString(),
        ends_at: new Date(form.ends_at).toISOString(),
      })
      .eq('id', id)
      .select()
      .single()

    if (error) throw error

    const { error: deleteError } = await supabase
      .from('event_ministries')
      .delete()
      .eq('event_id', id)

    if (deleteError) throw deleteError

    if (ministry_ids.length > 0) {
      const { error: assignmentError } = await supabase
        .from('event_ministries')
        .insert(
          ministry_ids.map((ministry_id) => ({
            event_id: id,
            ministry_id,
          })),
        )

      if (assignmentError) throw assignmentError
    }

    return event
  }

  const deleteEvent = async (id: string) => {
    const { error } = await supabase
      .from('events')
      .delete()
      .eq('id', id)

    if (error) throw error
  }

  return {
    fetchEvents,
    createEvent,
    updateEvent,
    deleteEvent,
  }
}
