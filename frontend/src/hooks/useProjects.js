import { useCallback, useEffect, useState } from 'react'
import { getProjects } from '../api/projects'

function normalizeProjects(payload) {
  if (Array.isArray(payload)) return payload
  if (Array.isArray(payload?.data)) return payload.data
  return []
}

export function useProjects() {
  const [projects, setProjects] = useState([])
  const [loading, setLoading]   = useState(true)
  const [error, setError]       = useState(null)

  const fetchProjects = useCallback(async () => {
    try {
      setLoading(true)
      const res = await getProjects()
      setProjects(normalizeProjects(res))
      setError(null)
    } catch (err) {
      setError(err?.message || 'Failed to load projects')
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => {
    fetchProjects()
  }, [fetchProjects])

  return { projects, loading, error, refetch: fetchProjects }
}

export default useProjects