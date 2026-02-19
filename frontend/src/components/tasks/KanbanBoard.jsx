import { useState } from 'react'
import {
  DndContext, DragOverlay,
  PointerSensor, useSensor, useSensors,
  closestCorners
} from '@dnd-kit/core'
import KanbanColumn from './KanbanColumn'
import TaskCard from './TaskCard'
import './Tasks.css'

export default function KanbanBoard({
  columns, tasksByStatus,
  onStatusChange, onTaskClick, onAddTask
}) {
  const [activeTask, setActiveTask] = useState(null)

  const columnIds = columns.map((c) => c.id)

  const allTasks = () => Object.values(tasksByStatus).flat()

  const sensors = useSensors(
    useSensor(PointerSensor, {
      activationConstraint: { distance: 8 }
    })
  )

  const handleDragStart = ({ active }) => {
    setActiveTask(allTasks().find((t) => t.id === active.id))
  }

  const handleDragEnd = ({ active, over }) => {
    setActiveTask(null)
    if (!over) return

    const draggedTask = allTasks().find((t) => t.id === active.id)
    if (!draggedTask) return

    // If we drop over a column body, over.id will be the column id.
    // If we drop over another card, over.id will be that card id.
    let destinationStatus = null
    if (columnIds.includes(over.id)) {
      destinationStatus = over.id
    } else {
      const overTask = allTasks().find((t) => t.id === over.id)
      destinationStatus = overTask?.status || null
    }

    if (!destinationStatus) return
    if (draggedTask.status === destinationStatus) return

    onStatusChange(draggedTask.id, destinationStatus)
  }

  return (
    <DndContext
      sensors={sensors}
      collisionDetection={closestCorners}
      onDragStart={handleDragStart}
      onDragEnd={handleDragEnd}
    >
      <div className="kanban-board">
        {columns.map(col => (
          <KanbanColumn
            key={col.id}
            column={col}
            tasks={tasksByStatus[col.id] || []}
            onTaskClick={onTaskClick}
            onAddTask={onAddTask}
          />
        ))}
      </div>

      <DragOverlay>
        {activeTask && (
          <TaskCard task={activeTask} onClick={() => {}} isDragging />
        )}
      </DragOverlay>
    </DndContext>
  )
}