import { createFileRoute } from '@tanstack/react-router'
import { ProtectedView } from '@/components/protected-view'

export const Route = createFileRoute('/driver')({ component: DriverPage })

function DriverPage() {
  return (
    <ProtectedView allowedRoles={['driver', 'admin']} title="Driver tools">
      <section className="panel role-card">
        <span className="eyebrow">Phase 1 access</span>
        <h1>Driver tools are protected and ready.</h1>
        <p className="muted">The live trip controls, GPS sharing indicator, wake lock, and active-trip feed will be added in Phase 2. Your account can already be signed in safely, and its role is controlled by the database.</p>
        <ul>
          <li>New accounts are passengers.</li>
          <li>Only an admin can grant driver access.</li>
          <li>GPS will be shared only during an active trip.</li>
        </ul>
      </section>
    </ProtectedView>
  )
}
