import { useSortable } from '@dnd-kit/sortable'
import { CSS } from '@dnd-kit/utilities'
import { format } from 'date-fns'
import { Calendar, AlertCircle } from 'lucide-react'

const PRIORITY_COLORS = {
  urgent: { bg: '#FFF0F3', border: '#E84855', text: '#E84855' },
  high:   { bg: '#FFF8E7', border: '#F0A500', text: '#F0A500' },
  normal: { bg: '#EBF5FF', border: '#2E86AB', text: '#2E86AB' },
  low:    { bg: '#F8F8F8', border: '#CBD5E0', text: '#718096' }
}

export default function TaskCard({ task, onClick, isDragging }) {
  const {
    attributes, listeners,
    setNodeRef, transform, transition, isDragging: isSorting
  } = useSortable({ id: task.id })

  const style = {
    transform: CSS.Transform.toString(transform),
    transition,
    opacity: isSorting ? 0.4 : 1
  }

  const priority = PRIORITY_COLORS[task.priority] || PRIORITY_COLORS.normal

  return (
    <div
      ref={setNodeRef}
      style={style}
      {...attributes}
      {...listeners}
      className={`task-card ${isDragging ? 'task-card--dragging' : ''}`}
      onClick={onClick}
    >
      {/* Priority border */}
      <div
        className="task-card-priority-bar"
        style={{ background: priority.border }}
      />

      <div className="task-card-body">
        <div className="task-card-header">
          <span
            className="task-priority-badge"
            style={{
              background: priority.bg,
              color: priority.text,
              border: `1px solid ${priority.border}`
            }}>
            {task.priority}
          </span>
          {task.overdue && (
            <AlertCircle size={14} color="#E84855" title="Overdue" />
          )}
        </div>

        <p className="task-card-title">{task.title}</p>

        <div className="task-card-footer">
          {task.due_date && (
            <span className={`task-due ${task.overdue ? 'task-due--overdue' : ''}`}>
              <Calendar size={12} />
              {format(new Date(task.due_date), 'MMM d')}
            </span>
          )}
          {task.assignee && (
            <div className="task-assignee" title={task.assignee.name}>
              {task.assignee.name.charAt(0).toUpperCase()}
            </div>
          )}
        </div>

        {task.labels?.length > 0 && (
          <div className="task-labels">
            {task.labels.map(label => (
              <span
                key={label.id}
                className="task-label"
                style={{ background: label.color + '22', color: label.color }}>
                {label.name}
              </span>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}