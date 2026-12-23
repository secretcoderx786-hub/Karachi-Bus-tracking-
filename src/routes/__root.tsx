import { HeadContent, Outlet, Scripts, createRootRoute } from '@tanstack/react-router'
import { AppShell } from '@/components/app-shell'
import { AuthProvider } from '@/lib/auth'
import '@/styles.css'

export const Route = createRootRoute({
  head: () => ({
    meta: [
      { charSet: 'utf-8' },
      { name: 'viewport', content: 'width=device-width, initial-scale=1' },
      { title: 'BusNow | Karachi bus tracking' },
      { name: 'description', content: 'A transparent Karachi bus tracking prototype for passengers, drivers, and operators.' },
    ],
  }),
  component: RootComponent,
})

function RootComponent() {
  return (
    <html lang="en">
      <head><HeadContent /></head>
      <body>
        <AuthProvider>
          <AppShell><Outlet /></AppShell>
        </AuthProvider>
        <Scripts />
      </body>
    </html>
  )
}
