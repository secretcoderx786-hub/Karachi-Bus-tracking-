import { createFileRoute } from '@tanstack/react-router'
import { ProtectedView } from '@/components/protected-view'

export const Route = createFileRoute('/admin')({ component: AdminPage })

function AdminPage() {
  return (
    <ProtectedView allowedRoles={['admin']} title="Admin console">
      <section className="panel role-card">
        <span className="eyebrow">Phase 1 access</span>
        <h1>Admin console foundation</h1>
        <p className="muted">Network editing, driver assignment, active trip controls, and report management will be added in Phase 2 and Phase 3. Database rules already reserve those actions for admins.</p>
        <ul>
          <li>Routes, stops, and stop order are stored in Supabase.</li>
          <li>Reports are private to admins.</li>
          <li>User roles cannot be changed by the user themselves.</li>
        </ul>
      </section>
    </ProtectedView>
  )
}
