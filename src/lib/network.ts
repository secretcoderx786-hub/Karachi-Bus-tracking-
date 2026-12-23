import { demoNetwork } from '@/data/demo-network'
import { supabase } from '@/lib/supabase'
import type { NetworkData, NetworkRoute, NetworkStop } from '@/types/network'

type RouteRow = { id: string; code: string; name_en: string; name_ur: string; is_demo: boolean; unverified: boolean }
type StopRow = { id: string; code: string; name_en: string; name_ur: string; latitude: number; longitude: number; is_demo: boolean; unverified: boolean }
type RouteStopRow = { route_id: string }

export async function loadNetwork(): Promise<NetworkData> {
  if (!supabase) return demoNetwork

  const [routesResult, stopsResult, routeStopsResult] = await Promise.all([
    supabase.from('routes').select('id, code, name_en, name_ur, is_demo, unverified').eq('is_active', true).order('code'),
    supabase.from('stops').select('id, code, name_en, name_ur, latitude, longitude, is_demo, unverified').eq('is_active', true).order('name_en'),
    supabase.from('route_stops').select('route_id'),
  ])

  if (routesResult.error || stopsResult.error || routeStopsResult.error) {
    return { ...demoNetwork, message: 'Supabase could not be reached, so this screen is showing bundled DEMO data.' }
  }

  const routes = (routesResult.data as RouteRow[]).map((route): NetworkRoute => ({
    id: route.id,
    code: route.code,
    nameEn: route.name_en,
    nameUr: route.name_ur,
    isDemo: route.is_demo,
    unverified: route.unverified,
    stopCount: (routeStopsResult.data as RouteStopRow[]).filter((item) => item.route_id === route.id).length,
  }))
  const stops = (stopsResult.data as StopRow[]).map((stop): NetworkStop => ({
    id: stop.id,
    code: stop.code,
    nameEn: stop.name_en,
    nameUr: stop.name_ur,
    latitude: stop.latitude,
    longitude: stop.longitude,
    isDemo: stop.is_demo,
    unverified: stop.unverified,
  }))

  return { routes, stops, source: 'supabase', message: 'Routes and stops are loaded from Supabase.' }
}
