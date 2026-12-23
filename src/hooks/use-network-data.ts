import { useEffect, useState } from 'react'
import { loadNetwork } from '@/lib/network'
import type { NetworkData } from '@/types/network'

export function useNetworkData() {
  const [data, setData] = useState<NetworkData | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    let active = true
    void loadNetwork().then((nextData) => {
      if (active) setData(nextData)
    }).finally(() => {
      if (active) setLoading(false)
    })
    return () => {
      active = false
    }
  }, [])

  return { data, loading }
}
