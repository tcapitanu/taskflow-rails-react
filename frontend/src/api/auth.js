import client from './client'
import axios from 'axios'

export const register = async (userData) => {
  const response = await axios.post('/auth/register', { user: userData })
  return response
}

export const login = async (credentials) => {
  const response = await axios.post('/auth/login', { user: credentials })
  return response
}

export const logout = async () => {
  const token = localStorage.getItem('token')
  await axios.delete('/auth/logout', {
    headers: { Authorization: `Bearer ${token}` }
  })
}

export const getMe = async () => {
  const response = await client.get('/users/me')
  return response.data
}