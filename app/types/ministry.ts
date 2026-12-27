export interface Ministry {
  id: string
  name: string
  description: string | null
  created_at: string
  updated_at: string
}

export interface MinistryForm {
  name: string
  description: string
}