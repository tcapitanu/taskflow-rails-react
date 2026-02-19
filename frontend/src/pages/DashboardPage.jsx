import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useAuth } from '../context/AuthContext'
import { useProjects } from '../hooks/useProjects'
import { createProject } from '../api/projects'
import toast from 'react-hot-toast'
import { Plus, FolderKanban, CheckCircle, Clock } from 'lucide-react'
import './Dashboard.css'

export default function DashboardPage() {
  const { user }                            = useAuth()
  const { projects, loading, refetch }      = useProjects()
  const [showModal, setShowModal]           = useState(false)
  const [form, setForm]                     = useState({ name: '', description: '' })
  const [creating, setCreating]             = useState(false)
  const navigate                            = useNavigate()

  const handleCreate = async (e) => {
    e.preventDefault()
    setCreating(true)
    try {
      const res = await createProject(form)
      toast.success('Project created!')
      refetch()
      setShowModal(false)
      setForm({ name: '', description: '' })
      navigate(`/projects/${res.data.id}`)
    } catch (error) {
      toast.error(error?.response?.data?.error || 'Failed to create project')
    } finally {
      setCreating(false)
    }
  }

  const hour = new Date().getHours()
  const greeting = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening'

  return (
    <div className="dashboard">
      <div className="dashboard-header">
        <div>
          <h1>{greeting}, {user?.name?.split(' ')[0]}! 👋</h1>
          <p className="dashboard-subtitle">Here's what's happening with your projects</p>
        </div>
        <button className="btn-accent" onClick={() => setShowModal(true)}>
          <Plus size={16} /> New Project
        </button>
      </div>

      <div className="dashboard-stats">
        <div className="stat-card">
          <div className="stat-icon" style={{ background: '#EBF5FF' }}>
            <FolderKanban size={20} color="var(--blue)" />
          </div>
          <div>
            <div className="stat-value">{projects.length}</div>
            <div className="stat-label">Active Projects</div>
          </div>
        </div>
        <div className="stat-card">
          <div className="stat-icon" style={{ background: '#FFF0F3' }}>
            <Clock size={20} color="var(--accent)" />
          </div>
          <div>
            <div className="stat-value">
              {projects.reduce((sum, p) => sum + (p.task_summary?.in_progress || 0), 0)}
            </div>
            <div className="stat-label">In Progress</div>
          </div>
        </div>
        <div className="stat-card">
          <div className="stat-icon" style={{ background: '#F0FFF4' }}>
            <CheckCircle size={20} color="var(--success)" />
          </div>
          <div>
            <div className="stat-value">
              {projects.reduce((sum, p) => sum + (p.task_summary?.done || 0), 0)}
            </div>
            <div className="stat-label">Completed</div>
          </div>
        </div>
      </div>

      {loading ? (
        <div className="dashboard-loading">Loading projects...</div>
      ) : projects.length === 0 ? (
        <div className="dashboard-empty">
          <FolderKanban size={48} color="var(--border)" />
          <h3>No projects yet</h3>
          <p>Create your first project to get started</p>
          <button className="btn-accent" onClick={() => setShowModal(true)}>
            <Plus size={16} /> Create Project
          </button>
        </div>
      ) : (
        <div className="projects-grid">
          {projects.map(project => (
            <div
              key={project.id}
              className="project-card"
              onClick={() => navigate(`/projects/${project.id}`)}>
              <div className="project-card-header">
                <div className="project-card-icon">
                  {project.name.charAt(0).toUpperCase()}
                </div>
                <span className={`project-status ${project.status}`}>
                  {project.status}
                </span>
              </div>
              <h3 className="project-card-name">{project.name}</h3>
              <p className="project-card-desc">
                {project.description || 'No description'}
              </p>
              <div className="project-card-progress">
                <div className="progress-bar">
                  <div
                    className="progress-fill"
                    style={{ width: `${project.completion}%` }}
                  />
                </div>
                <span className="progress-label">{project.completion}%</span>
              </div>
              <div className="project-card-footer">
                <span>{project.task_summary?.total || 0} tasks</span>
                <span>{project.task_summary?.done || 0} done</span>
              </div>
            </div>
          ))}
        </div>
      )}

      {showModal && (
        <div className="modal-overlay" onClick={() => setShowModal(false)}>
          <div className="modal" onClick={e => e.stopPropagation()}>
            <h3>Create New Project</h3>
            <form onSubmit={handleCreate} className="modal-form">
              <div className="form-group">
                <label>Project name</label>
                <input
                  type="text"
                  value={form.name}
                  onChange={e => setForm({ ...form, name: e.target.value })}
                  placeholder="e.g. Website Redesign"
                  required
                  autoFocus
                />
              </div>
              <div className="form-group">
                <label>Description (optional)</label>
                <textarea
                  value={form.description}
                  onChange={e => setForm({ ...form, description: e.target.value })}
                  placeholder="What is this project about?"
                  rows={3}
                />
              </div>
              <div className="modal-actions">
                <button type="button" className="btn-ghost"
                  onClick={() => setShowModal(false)}>Cancel</button>
                <button type="submit" className="btn-accent" disabled={creating}>
                  {creating ? 'Creating...' : 'Create Project'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}