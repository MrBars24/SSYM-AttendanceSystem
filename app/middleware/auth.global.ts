export default defineNuxtRouteMiddleware(async (to) => {
  const publicRoutes = ['/login', '/access-denied']

  if (publicRoutes.includes(to.path)) return

  const supabase = useSupabaseClient()

  // Check the actual authenticated session
  const {
    data: { session },
    error: sessionError,
  } = await supabase.auth.getSession()

  if (sessionError || !session) {
    return navigateTo('/login')
  }

  const userId = session.user.id

  // Verify that the account is active
  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .select('id, is_active')
    .eq('id', userId)
    .maybeSingle()

  if (profileError || !profile || !profile.is_active) {
    await supabase.auth.signOut()
    return navigateTo('/access-denied')
  }

  // Check global roles
  const { data: globalRoles, error: rolesError } = await supabase
    .from('user_roles')
    .select('role')
    .eq('user_id', userId)

  // Check ministry-specific roles
  const { data: ministryRoles, error: ministryError } = await supabase
    .from('ministry_officers')
    .select('role')
    .eq('user_id', userId)

  if (rolesError || ministryError) {
    return navigateTo('/access-denied')
  }

  const hasAccess = (globalRoles?.length ?? 0) > 0 || (ministryRoles?.length ?? 0) > 0

  if (!hasAccess) {
    return navigateTo('/access-denied')
  }
})
