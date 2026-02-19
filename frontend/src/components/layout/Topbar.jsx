import { Menu, Bell } from 'lucide-react'
import { useAuth } from '../../context/AuthContext'
import './Layout.css'

export default function Topbar({ onMenuClick }) {
  const { user } = useAuth()

  return (
    <header className="topbar">
      <button className="topbar-menu" onClick={onMenuClick}>
        <Menu size={20} />
      </button>
      <div className="topbar-right">
        <button className="topbar-icon"><Bell size={18} /></button>
        <div className="topbar-avatar">
          {user?.name?.charAt(0).toUpperCase()}
        </div>
      </div>
    </header>
  )
}