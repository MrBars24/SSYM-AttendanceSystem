
import type { Member, MemberForm } from '~/types/member'

export const useMembers = () => {
  const supabase = useSupabaseClient()

  const fetchMembers = async () => {
    const { data, error } = await supabase
      .from('members')
      .select(`
        *,
        member_ministries (
          ministry:ministries (
            id,
            name
          )
        )
      `)
      .order('created_at', { ascending: false })

    if (error) throw error

    return (data ?? []) as unknown as Member[]
  }

  const generateMemberCode = () => {
    const random = crypto.randomUUID()
      .replace(/-/g, '')
      .slice(0, 8)
      .toUpperCase()

    return `SSP-${random}`
  }

  const createMember = async (form: MemberForm) => {
    const { data: member, error } = await supabase
      .from('members')
      .insert({
        member_code: generateMemberCode(),
        first_name: form.first_name.trim(),
        last_name: form.last_name.trim(),
        email: form.email.trim() || null,
        contact_number: form.contact_number.trim() || null,
        is_active: true,
      })
      .select()
      .single()

    if (error) throw error

    if (form.ministry_ids.length > 0) {
      const assignments = form.ministry_ids.map((ministry_id) => ({
        member_id: member.id,
        ministry_id,
      }))

      const { error: assignmentError } = await supabase
        .from('member_ministries')
        .insert(assignments)

      if (assignmentError) {
        throw assignmentError
      }
    }

    return member
  }

  const updateMember = async (
    id: string,
    form: MemberForm,
  ) => {
    const { data: member, error } = await supabase
      .from('members')
      .update({
        first_name: form.first_name.trim(),
        last_name: form.last_name.trim(),
        email: form.email.trim() || null,
        contact_number: form.contact_number.trim() || null,
      })
      .eq('id', id)
      .select()
      .single()

    if (error) throw error

    const { error: deleteError } = await supabase
      .from('member_ministries')
      .delete()
      .eq('member_id', id)

    if (deleteError) throw deleteError

    if (form.ministry_ids.length > 0) {
      const assignments = form.ministry_ids.map((ministry_id) => ({
        member_id: id,
        ministry_id,
      }))

      const { error: assignmentError } = await supabase
        .from('member_ministries')
        .insert(assignments)

      if (assignmentError) throw assignmentError
    }

    return member
  }

  const updateMemberStatus = async (
    id: string,
    is_active: boolean,
  ) => {
    const { error } = await supabase
      .from('members')
      .update({ is_active })
      .eq('id', id)

    if (error) throw error
  }

  return {
    fetchMembers,
    createMember,
    updateMember,
    updateMemberStatus,
  }
}
