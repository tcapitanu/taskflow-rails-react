import client from './client'

export const getProjects = async () => {
  const response = await client.get('/projects')
  return response.data
}

export const getProject = async (id) => {
  const response = await client.get(`/projects/${id}`)
  return response.data
}

export const createProject = async (data) => {
  const project = { status: 'active', ...data }
  const response = await client.post('/projects', { project })
  return response.data
}

export const updateProject = async (id, data) => {
  const project = { ...data }
  if (!project.status) project.status = 'active'
  const response = await client.patch(`/projects/${id}`, { project })
  return response.data
}

export const inviteMember = async (projectId, email, role) => {
  const response = await client.post(`/projects/${projectId}/invite`, { email, role })
  return response.data
}

export const getActivities = async (projectId) => {
  const response = await client.get(`/projects/${projectId}/activities`)
  return response.data
}