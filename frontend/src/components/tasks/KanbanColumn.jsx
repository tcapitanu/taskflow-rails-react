import { useDroppable } from '@dnd-kit/core'
import { SortableContext, verticalListSortingStrategy } from '@dnd-kit/sortable'
import TaskCard from './TaskCard'
import { Plus } from 'lucide-react'

export default function KanbanColumn({ column, tasks, onTaskClick, onAddTask }) {
  const { setNodeRef, isOver } = useDroppable({ id: column.id })

  return (
    <div className={`kanban-column ${isOver ? 'kanban-column--over' : ''}`}>
      <div className="kanban-column-header">
        <div className="kanban-column-title">
          <span
            className="kanban-column-dot"
            style={{ background: column.color }}
          />
          <span>{column.label}</span>
          <span className="kanban-column-count">{tasks.length}</span>
        </div>
        <button
          className="kanban-add-btn"
          onClick={() => onAddTask(column.id)}
          title="Add task">
          <Plus size={15} />
        </button>
      </div>

      <div className="kanban-column-body" ref={setNodeRef}>
        <SortableContext
          items={tasks.map(t => t.id)}
          strategy={verticalListSortingStrategy}>
          {tasks.map(task => (
            <TaskCard
              key={task.id}
              task={task}
              onClick={() => onTaskClick(task)}
            />
          ))}
        </SortableContext>

        {tasks.length === 0 && (
          <div className="kanban-empty">
            Drop tasks here
          </div>
        )}
      </div>
    </div>
  )
}