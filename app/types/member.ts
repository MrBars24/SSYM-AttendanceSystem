export interface Member {
  id: string
  member_code: string
  user_id: string | null
  first_name: string
  last_name: string
  email: string | null
  contact_number: string | null
  qr_token_hash: string | null
  is_active: boolean
  created_at: string
  updated_at: string
  member_ministries?: {
    ministry: Ministry | null
  }[]
}

export interface MemberForm {
  first_name: string
  last_name: string
  email: string
  contact_number: string
  ministry_ids: string[]
}
