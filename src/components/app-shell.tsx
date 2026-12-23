import { Link, useLocation } from '@tanstack/react-router'
import type { ReactNode } from 'react'
import { useAuth } from '@/lib/auth'

export function AppShell({ children }: { children: ReactNode }) {
  const { role, session, signOut } = useAuth()
  const location = useLocation()

  return (
    <div className="app-shell">
      <header className="site-header">
        <Link className="brand" to="/" aria-label="BusNow home">
          <img src="/busnow-logo.svg" alt="BusNow" />
        </Link>
        <nav className="desktop-nav" aria-label="Primary navigation">
          <Link className={location.pathname === '/' ? 'active' : ''} to="/">Find a route</Link>
          {role === 'driver' || role === 'admin' ? <Link className={location.pathname === '/driver' ? 'active' : ''} to="/driver">Driver</Link> : null}
          {role === 'admin' ? <Link className={location.pathname === '/admin' ? 'active' : ''} to="/admin">Admin</Link> : null}
          {session ? <button className="text-button" type="button" onClick={() => void signOut()}>Sign out</button> : <Link className="button button-small" to="/login">Log in</Link>}
        </nav>
      </header>
      <main className="page-content">{children}</main>
      <footer className="site-footer">
        <span>University prototype</span>
        <span>Not an official government service</span>
      </footer>
    </div>
  )
}
