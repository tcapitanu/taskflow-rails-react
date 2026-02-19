import client from './client'
import axios from 'axios'

const rawBase = import.meta.env.VITE_API_BASE_URL || ''
const apiBase = rawBase.replace(/\/$/, '')

const authClient = axios.create({
  baseURL: apiBase,
  headers: {
    'Content-Type': 'application/json'
  }
})

export const register = async (userData) => {
  const response = await authClient.post('/auth/register', { user: userData })
  return response
}

export const login = async (credentials) => {
  const response = await authClient.post('/auth/login', { user: credentials })
  return response
}

export const logout = async () => {
  const token = localStorage.getItem('token')
  await authClient.delete('/auth/logout', {
    headers: { Authorization: `Bearer ${token}` }
  })
}

export const getMe = async () => {
  const response = await client.get('/users/me')
  return response.data
}