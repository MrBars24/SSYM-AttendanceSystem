import type { Ministry, MinistryForm } from '~/types/ministry'

export const useMinistries = () => {
  const supabase = useSupabaseClient()

  const asyncFetch = async () => {
    const { data, error } = await supabase
      .from('ministries')
      .select('*')
      .order('name', { ascending: true })

    if (error) {
        console.error('Supabase ministry fetch error:', error)
        throw error
    }

    console.log('Ministries fetched:', data)

    return data as Ministry[]
  }

  const createMinistry = async (form: MinistryForm) => {
    const { data, error } = await supabase
      .from('ministries')
      .insert({
        name: form.name.trim(),
        description: form.description.trim() || null,
      } as any)
      .select()
      .single()

    if (error) throw error

    return data as Ministry
  }

  const updateMinistry = async (
    id: string,
    form: MinistryForm,
  ) => {
    const { data, error } = await supabase
      .from('ministries')
      .update({
        name: form.name.trim(),
        description: form.description.trim() || null,
      })
      .eq('id', id)
      .select()
      .single()

    if (error) throw error

    return data as Ministry
  }

  const deleteMinistry = async (id: string) => {
    const { error } = await supabase
      .from('ministries')
      .delete()
      .eq('id', id)

    if (error) throw error
  }

  return {
    asyncFetch,
    createMinistry,
    updateMinistry,
    deleteMinistry,
  }
}