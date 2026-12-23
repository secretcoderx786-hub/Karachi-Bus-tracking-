import { Link } from '@tanstack/react-router'
import { useNetworkData } from '@/hooks/use-network-data'

export const Route = createFileRoute('/')({
  component: HomePage,
})

function HomePage() {
  const { data, loading } = useNetworkData()

  return (
    <div className="content-grid">
      <section className="hero panel panel-dark">
        <div>
          <span className="eyebrow eyebrow-light">Karachi commuter guide</span>
          <h1>Know your route before you wait.</h1>
          <p>BusNow helps daily commuters and students understand route options with honest data labels. Arrival times remain unavailable until reliable GPS data exists.</p>
        </div>
        <div className="hero-actions">
          <a className="button button-light" href="#routes">Browse routes</a>
          <Link className="button button-outline-light" to="/login">Driver or admin login</Link>
        </div>
      </section>

      <section className="trust-strip" aria-label="Data status">
        <span className={data?.source === 'supabase' ? 'status status-live' : 'status status-demo'}>{data?.source === 'supabase' ? 'LIVE DATA SOURCE' : 'DEMO DATA'}</span>
        <span>{data?.message ?? 'Checking the network source…'}</span>
      </section>

      <section id="routes" className="stack">
        <div className="section-heading">
          <div><span className="eyebrow">Passenger view</span><h2>Routes to explore</h2></div>
          <span className="muted">ETA unavailable</span>
        </div>
        {loading ? <div className="panel">Loading routes…</div> : null}
        {!loading && data?.routes.length === 0 ? <div className="panel">No active routes are available yet.</div> : null}
        <div className="route-grid">
          {data?.routes.map((route) => (
            <article className="panel route-card" key={route.id}>
              <div className="route-card-top">
                <span className="route-code">{route.code}</span>
                <div className="badge-row"><span className="badge badge-demo">{route.isDemo ? 'DEMO' : 'LIVE'}</span>{route.unverified ? <span className="badge badge-warning">Unverified route</span> : null}</div>
              </div>
              <h3>{route.nameEn}</h3>
              <p className="urdu" lang="ur">{route.nameUr}</p>
              <p className="muted">{route.stopCount} stops · ETA unavailable</p>
            </article>
          ))}
        </div>
      </section>

      <section className="info-grid">
        <div className="panel stack"><span className="eyebrow">Trust first</span><h2>Every label means something</h2><p>DEMO means simulated or approximate. LIVE will mean a recent GPS update. STALE and OFFLINE will be shown when data is old or unavailable.</p></div>
        <div className="panel stack"><span className="eyebrow">Prototype note</span><h2>Built for a pilot</h2><p>An SMTA or official API partnership is future scope. BusNow does not scrape or claim an official government feed.</p></div>
      </section>
    </div>
  )
}

function createFileRoute(path: '/') {
  return { path, component: HomePage }
}
