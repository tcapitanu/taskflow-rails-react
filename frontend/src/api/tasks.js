import client from './client'

export const getTasks = async (projectId, filters = {}) => {
  const response = await client.get(`/projects/${projectId}/tasks`, { params: filters })
  return response.data
}

export const getTask = async (id) => {
  const response = await client.get(`/tasks/${id}`)
  return response.data
}

export const createTask = async (projectId, data) => {
  const response = await client.post(`/projects/${projectId}/tasks`, { task: data })
  return response.data
}

export const updateTask = async (id, data) => {
  const response = await client.patch(`/tasks/${id}`, { task: data })
  return response.data
}

export const updateTaskStatus = async (id, status) => {
  const response = await client.patch(`/tasks/${id}/status`, { status })
  return response.data
}

export const deleteTask = async (id) => {
  const response = await client.delete(`/tasks/${id}`)
  return response.data
}

export const getComments = async (taskId) => {
  const response = await client.get(`/tasks/${taskId}/comments`)
  return response.data
}

export const createComment = async (taskId, body) => {
  const response = await client.post(`/tasks/${taskId}/comments`, { body })
  return response.data
}