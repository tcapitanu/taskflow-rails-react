import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter } from 'react-router-dom'
import { Toaster } from 'react-hot-toast'
import { AuthProvider } from './context/AuthContext'
import App from './App.jsx'
import './index.css'

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <BrowserRouter>
      <AuthProvider>
        <App />
        <Toaster
          position="top-right"
          toastOptions={{
            duration: 3000,
            style: {
              background: '#1E3A5F',
              color: '#fff',
              borderRadius: '8px',
              fontSize: '14px'
            },
            success: { iconTheme: { primary: '#27AE60', secondary: '#fff' } },
            error:   { iconTheme: { primary: '#E84855', secondary: '#fff' } }
          }}
        />
      </AuthProvider>
    </BrowserRouter>
  </StrictMode>
)