import { useState, useEffect } from 'react'
import { getTask, getComments, createComment } from '../../api/tasks'
import { format } from 'date-fns'
import { X, Send, Calendar, Flag, User } from 'lucide-react'
import toast from 'react-hot-toast'

export default function TaskModal({ taskId, onClose }) {
  const [task, setTask]         = useState(null)
  const [comments, setComments] = useState([])
  const [comment, setComment]   = useState('')
  const [sending, setSending]   = useState(false)

  useEffect(() => {
    getTask(taskId).then(res => setTask(res.data))
    getComments(taskId).then(res => setComments(res.data || []))
  }, [taskId])

  const handleComment = async (e) => {
    e.preventDefault()
    if (!comment.trim()) return
    setSending(true)
    try {
      const res = await createComment(taskId, comment)
      setComments(prev => [res.data, ...prev])
      setComment('')
    } catch {
      toast.error('Failed to add comment')
    } finally {
      setSending(false)
    }
  }

  if (!task) return (
    <div className="modal-overlay">
      <div className="modal modal--wide">
        <p style={{ padding: 20, color: 'var(--text-muted)' }}>Loading...</p>
      </div>
    </div>
  )

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal modal--wide modal--tall" onClick={e => e.stopPropagation()}>
        <div className="modal-header">
          <h3>{task.title}</h3>
          <button className="modal-close" onClick={onClose}>
            <X size={18} />
          </button>
        </div>

        <div className="task-modal-body">
          <div className="task-modal-main">
            <div className="task-meta-row">
              <div className="task-meta-item">
                <Flag size={14} />
                <span className={`task-priority-badge priority-${task.priority}`}>
                  {task.priority}
                </span>
              </div>
              <div className="task-meta-item">
                <span className={`task-status-badge status-${task.status}`}>
                  {task.status === 'in_progress' ? 'In Progress'
                    : task.status === 'todo' ? 'Backlog' : 'Done'}
                </span>
              </div>
              {task.due_date && (
                <div className="task-meta-item">
                  <Calendar size={14} />
                  <span className={task.overdue ? 'text-danger' : ''}>
                    {format(new Date(task.due_date), 'MMM d, yyyy')}
                    {task.overdue ? ' (Overdue)' : ''}
                  </span>
                </div>
              )}
              {task.assignee && (
                <div className="task-meta-item">
                  <User size={14} />
                  <span>{task.assignee.name}</span>
                </div>
              )}
            </div>

            {task.description && (
              <div className="task-description">
                <h4>Description</h4>
                <p>{task.description}</p>
              </div>
            )}

            <div className="task-comments">
              <h4>Comments ({comments.length})</h4>

              <form onSubmit={handleComment} className="comment-form">
                <input
                  value={comment}
                  onChange={e => setComment(e.target.value)}
                  placeholder="Add a comment..."
                />
                <button type="submit" disabled={sending || !comment.trim()}>
                  <Send size={15} />
                </button>
              </form>

              <div className="comments-list">
                {comments.map(c => (
                  <div key={c.id} className="comment">
                    <div className="comment-avatar">
                      {c.author.name.charAt(0).toUpperCase()}
                    </div>
                    <div className="comment-content">
                      <div className="comment-header">
                        <span className="comment-author">{c.author.name}</span>
                        <span className="comment-time">
                          {format(new Date(c.created_at), 'MMM d, HH:mm')}
                        </span>
                      </div>
                      <p className="comment-body">{c.body}</p>
                    </div>
                  </div>
                ))}
                {comments.length === 0 && (
                  <p className="no-comments">No comments yet. Be the first!</p>
                )}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}