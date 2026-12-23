import { useEffect, type PropsWithChildren } from 'react'
import { Link, useNavigate } from '@tanstack/react-router'
import { useAuth, type UserRole } from '@/lib/auth'

type ProtectedViewProps = PropsWithChildren<{
  allowedRoles: UserRole[]
  title: string
}>

export function ProtectedView({ allowedRoles, children, title }: ProtectedViewProps) {
  const { loading, role, session } = useAuth()
  const navigate = useNavigate()

  useEffect(() => {
    if (!loading && !session) void navigate({ to: '/login' })
  }, [loading, navigate, session])

  if (loading) return <div className="panel">Checking your account…</div>
  if (!session) return <div className="panel">Redirecting to login…</div>
  if (!role || !allowedRoles.includes(role)) {
    return (
      <section className="panel stack">
        <span className="eyebrow">Access needed</span>
        <h1>{title}</h1>
        <p>This area is available only to an approved BusNow team role.</p>
        <Link className="button button-secondary" to="/">Return to passenger view</Link>
      </section>
    )
  }

  return <>{children}</>
}
