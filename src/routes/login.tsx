import { useState, type FormEvent } from 'react'
import { Link, createFileRoute, useNavigate } from '@tanstack/react-router'
import { isSupabaseConfigured, supabase } from '@/lib/supabase'
import { useAuth, type UserRole } from '@/lib/auth'

export const Route = createFileRoute('/login')({ component: LoginPage })

type Mode = 'login' | 'signup'

function destinationForRole(role: UserRole | null): '/' | '/driver' | '/admin' {
  if (role === 'admin') return '/admin'
  if (role === 'driver') return '/driver'
  return '/'
}

function LoginPage() {
  const { refreshProfile } = useAuth()
  const navigate = useNavigate()
  const [mode, setMode] = useState<Mode>('login')
  const [displayName, setDisplayName] = useState('')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [message, setMessage] = useState('')
  const [success, setSuccess] = useState(false)
  const [pending, setPending] = useState(false)

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    setMessage('')
    setSuccess(false)
    if (!supabase || !isSupabaseConfigured) {
      setMessage('Supabase is not connected. Add the two public Supabase settings before creating an account.')
      return
    }
    if (password.length < 6) {
      setMessage('Password must be at least 6 characters.')
      return
    }

    setPending(true)
    const result = mode === 'login'
      ? await supabase.auth.signInWithPassword({ email, password })
      : await supabase.auth.signUp({ email, password, options: { data: { display_name: displayName.trim() || 'Passenger' } } })
    setPending(false)

    if (result.error) {
      setMessage(result.error.message)
      return
    }
    if (mode === 'signup' && !result.data.session) {
      setSuccess(true)
      setMessage('Account created. If email confirmation is enabled in Supabase, check your inbox before logging in.')
      return
    }

    const role = await refreshProfile(result.data.session)
    await navigate({ to: destinationForRole(role) })
  }

  return (
    <section className="panel form-card">
      <span className="eyebrow">BusNow account</span>
      <h1>{mode === 'login' ? 'Welcome back' : 'Create a passenger account'}</h1>
      <p className="muted">New accounts start as passengers. Only an admin can grant driver or admin access.</p>
      {!isSupabaseConfigured ? <p className="form-message">Login is ready, but Supabase is not connected in this environment. Passenger demo data remains available.</p> : null}
      {message ? <p className={success ? 'form-message success' : 'form-message'}>{message}</p> : null}
      <form onSubmit={(event) => void submit(event)}>
        {mode === 'signup' ? <label>Display name<input value={displayName} onChange={(event) => setDisplayName(event.target.value)} maxLength={80} autoComplete="name" /></label> : null}
        <label>Email<input type="email" value={email} onChange={(event) => setEmail(event.target.value)} required autoComplete="email" /></label>
        <label>Password<input type="password" value={password} onChange={(event) => setPassword(event.target.value)} required minLength={6} autoComplete={mode === 'login' ? 'current-password' : 'new-password'} /></label>
        <button className="button" type="submit" disabled={pending}>{pending ? 'Please wait…' : mode === 'login' ? 'Log in' : 'Create account'}</button>
      </form>
      <p className="auth-switch">
        {mode === 'login' ? 'New to BusNow?' : 'Already have an account?'}{' '}
        <button type="button" onClick={() => { setMode(mode === 'login' ? 'signup' : 'login'); setMessage(''); setSuccess(false) }}>{mode === 'login' ? 'Create an account' : 'Log in instead'}</button>
      </p>
      <Link className="muted" to="/">Continue as a passenger</Link>
    </section>
  )
}
