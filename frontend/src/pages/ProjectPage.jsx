import { useCallback, useEffect, useState } from 'react'
import { useParams } from 'react-router-dom'
import { getProject } from '../api/projects'
import { getTasks, updateTaskStatus } from '../api/tasks'
import toast from 'react-hot-toast'
import KanbanBoard from '../components/tasks/KanbanBoard'
import TaskModal from '../components/tasks/TaskModal'
import CreateTaskModal from '../components/tasks/CreateTaskModal'
import { Plus, Users, BarChart2 } from 'lucide-react'
import './Project.css'

const COLUMNS = [
  { id: 'todo',        label: 'Backlog',     color: '#718096' },
  { id: 'in_progress', label: 'In Progress', color: '#2E86AB' },
  { id: 'done',        label: 'Done',        color: '#27AE60' }
]

export default function ProjectPage() {
  const { id }                          = useParams()
  const [project, setProject]           = useState(null)
  const [tasks, setTasks]               = useState([])
  const [loading, setLoading]           = useState(true)
  const [selectedTask, setSelectedTask] = useState(null)
  const [showCreate, setShowCreate]     = useState(false)
  const [createStatus, setCreateStatus] = useState('todo')

  const fetchData = useCallback(async () => {
    setLoading(true)
    try {
      const [projectRes, tasksRes] = await Promise.all([
        getProject(id),
        getTasks(id)
      ])
      setProject(projectRes.data)
      setTasks(tasksRes.data || [])
    } catch {
      toast.error('Failed to load project')
    } finally {
      setLoading(false)
    }
  }, [id])

  useEffect(() => {
    fetchData()
  }, [fetchData])

  const handleStatusChange = async (taskId, newStatus) => {
    // Optimistic update — update UI immediately before API call
    setTasks(prev => prev.map(t =>
      t.id === taskId ? { ...t, status: newStatus } : t
    ))
    try {
      await updateTaskStatus(taskId, newStatus)
    } catch {
      toast.error('Failed to update status')
      fetchData() // Revert on failure
    }
  }

  const handleTaskCreated = (newTask) => {
    setTasks(prev => [...prev, newTask])
    setShowCreate(false)
    toast.success('Task created!')
  }

  const handleAddTask = (status) => {
    setCreateStatus(status)
    setShowCreate(true)
  }

  if (loading) return <div className="page-loading">Loading project...</div>
  if (!project) return <div className="page-loading">Project not found</div>

  const tasksByStatus = COLUMNS.reduce((acc, col) => {
    acc[col.id] = tasks.filter(t => t.status === col.id)
    return acc
  }, {})

  return (
    <div className="project-page">
      {/* Header */}
      <div className="project-header">
        <div className="project-header-left">
          <div className="project-icon">
            {project.name.charAt(0).toUpperCase()}
          </div>
          <div>
            <h1 className="project-title">{project.name}</h1>
            <p className="project-desc">{project.description}</p>
          </div>
        </div>
        <div className="project-header-right">
          <div className="project-meta">
            <Users size={14} />
            <span>{project.members?.length || 0} members</span>
          </div>
          <div className="project-meta">
            <BarChart2 size={14} />
            <span>{project.completion}% complete</span>
          </div>
          <button className="btn-accent" onClick={() => handleAddTask('todo')}>
            <Plus size={16} /> Add Task
          </button>
        </div>
      </div>

      {/* Progress Bar */}
      <div className="project-progress-bar">
        <div
          className="project-progress-fill"
          style={{ width: `${project.completion}%` }}
        />
      </div>

      {/* Sprint Label */}
      <div className="sprint-header">
        <div className="sprint-badge">🏃 Current Sprint</div>
        <div className="sprint-stats">
          {COLUMNS.map(col => (
            <span key={col.id} className="sprint-stat">
              <span className="sprint-dot" style={{ background: col.color }} />
              {col.label}: {tasksByStatus[col.id].length}
            </span>
          ))}
        </div>
      </div>

      {/* Kanban Board */}
      <KanbanBoard
        columns={COLUMNS}
        tasksByStatus={tasksByStatus}
        onStatusChange={handleStatusChange}
        onTaskClick={setSelectedTask}
        onAddTask={handleAddTask}
      />

      {/* Task Detail Modal */}
      {selectedTask && (
        <TaskModal
          taskId={selectedTask.id}
          onClose={() => setSelectedTask(null)}
        />
      )}

      {/* Create Task Modal */}
      {showCreate && (
        <CreateTaskModal
          projectId={id}
          defaultStatus={createStatus}
          members={project.members || []}
          onClose={() => setShowCreate(false)}
          onCreated={handleTaskCreated}
        />
      )}
    </div>
  )
}