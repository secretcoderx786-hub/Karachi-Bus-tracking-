import { createContext, type PropsWithChildren, useContext, useEffect, useMemo, useState } from 'react'
import type { Session } from '@supabase/supabase-js'
import { supabase } from '@/lib/supabase'

export type UserRole = 'passenger' | 'driver' | 'admin'

type AuthContextValue = {
  session: Session | null
  role: UserRole | null
  loading: boolean
  signOut: () => Promise<void>
  refreshProfile: (currentSession?: Session | null) => Promise<UserRole | null>
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined)

function isUserRole(value: unknown): value is UserRole {
  return value === 'passenger' || value === 'driver' || value === 'admin'
}

export function AuthProvider({ children }: PropsWithChildren) {
  const [session, setSession] = useState<Session | null>(null)
  const [role, setRole] = useState<UserRole | null>(null)
  const [loading, setLoading] = useState(true)

  const refreshProfile = async (currentSession: Session | null = session): Promise<UserRole | null> => {
    if (!supabase || !currentSession) {
      setRole(null)
      return null
    }

    const { data, error } = await supabase.from('profiles').select('role').eq('id', currentSession.user.id).maybeSingle()
    if (error) {
      setRole(null)
      return null
    }

    const nextRole = isUserRole(data?.role) ? data.role : 'passenger'
    setRole(nextRole)
    return nextRole
  }

  useEffect(() => {
    if (!supabase) {
      setLoading(false)
      return
    }

    let active = true
    void supabase.auth.getSession().then(({ data }) => {
      if (!active) return
      setSession(data.session)
      return refreshProfile(data.session)
    }).finally(() => {
      if (active) setLoading(false)
    })

    const { data: listener } = supabase.auth.onAuthStateChange((event, nextSession) => {
      if (!active) return
      setSession(nextSession)
      if (event === 'SIGNED_OUT') {
        setRole(null)
        return
      }
      void (async () => {
        await refreshProfile(nextSession)
      })()
    })

    return () => {
      active = false
      listener.subscription.unsubscribe()
    }
  }, [])

  const value = useMemo<AuthContextValue>(() => ({
    session,
    role,
    loading,
    signOut: async () => {
      if (supabase) await supabase.auth.signOut()
    },
    refreshProfile,
  }), [loading, refreshProfile, role, session])

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth(): AuthContextValue {
  const value = useContext(AuthContext)
  if (!value) throw new Error('useAuth must be used inside AuthProvider')
  return value
}
