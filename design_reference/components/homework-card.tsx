import Link from 'next/link'
import { Card, CardContent } from '@/components/ui/card'
import { Badge } from '@/components/ui/badge'
import { Progress } from '@/components/ui/progress'
import { Homework } from '@/lib/types'
import { Calendar, CheckCircle2, Clock, ArrowRight } from 'lucide-react'
import { cn } from '@/lib/utils'

interface HomeworkCardProps {
  homework: Homework
  isCompleted?: boolean
}

function formatDueDate(date: Date): string {
  const now = new Date()
  const diff = date.getTime() - now.getTime()
  const days = Math.ceil(diff / (1000 * 60 * 60 * 24))

  if (days < 0) return 'Overdue'
  if (days === 0) return 'Due today'
  if (days === 1) return 'Due tomorrow'
  if (days <= 7) return `Due in ${days} days`
  return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })
}

function formatCompletedDate(date: Date): string {
  return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })
}

function getDueStatus(date: Date): 'urgent' | 'soon' | 'normal' {
  const now = new Date()
  const diff = date.getTime() - now.getTime()
  const days = Math.ceil(diff / (1000 * 60 * 60 * 24))

  if (days <= 1) return 'urgent'
  if (days <= 3) return 'soon'
  return 'normal'
}

export function HomeworkCard({ homework, isCompleted = false }: HomeworkCardProps) {
  const dueStatus = getDueStatus(homework.dueDate)

  const cardContent = (
    <Card className={cn(
      'group border-border/60 bg-card/80 shadow-none transition-all duration-300 hover:border-border hover:shadow-sm',
      isCompleted && 'opacity-70',
      !isCompleted && 'cursor-pointer hover:border-primary/30'
    )}>
      <CardContent className="p-5">
        <div className="flex flex-col gap-4">
          <div className="flex items-start justify-between gap-4">
            <div className="flex-1 space-y-1.5">
              <div className="flex items-center gap-2">
                <Badge 
                  variant="outline" 
                  className="border-primary/20 bg-primary/5 text-primary font-normal text-xs"
                >
                  {homework.subjectTitle}
                </Badge>
              </div>
              <h3 className={cn(
                'font-serif text-lg font-semibold leading-snug text-foreground',
                isCompleted && 'line-through decoration-muted-foreground/40'
              )}>
                {homework.title}
              </h3>
              <p className="text-sm text-muted-foreground leading-relaxed">
                {homework.description}
              </p>
            </div>
            
            {isCompleted ? (
              <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-primary/10">
                <CheckCircle2 className="h-5 w-5 text-primary" />
              </div>
            ) : (
              <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-muted transition-colors group-hover:bg-primary/10">
                <ArrowRight className="h-5 w-5 text-muted-foreground transition-colors group-hover:text-primary" />
              </div>
            )}
          </div>

          <div className="flex items-center justify-between gap-4">
            {!isCompleted ? (
              <>
                <div className="flex items-center gap-4 text-sm">
                  <div className={cn(
                    'flex items-center gap-1.5',
                    dueStatus === 'urgent' && 'text-destructive',
                    dueStatus === 'soon' && 'text-chart-5',
                    dueStatus === 'normal' && 'text-muted-foreground'
                  )}>
                    <Clock className="h-3.5 w-3.5" />
                    <span className="font-medium">{formatDueDate(homework.dueDate)}</span>
                  </div>
                </div>
                <div className="flex items-center gap-3 flex-1 max-w-32">
                  <Progress value={homework.progress} className="h-1.5" />
                  <span className="text-xs text-muted-foreground font-medium tabular-nums">
                    {homework.progress}%
                  </span>
                </div>
              </>
            ) : (
              <div className="flex items-center gap-1.5 text-sm text-muted-foreground">
                <Calendar className="h-3.5 w-3.5" />
                <span>Completed {formatCompletedDate(homework.completedAt!)}</span>
              </div>
            )}
          </div>
        </div>
      </CardContent>
    </Card>
  )

  if (isCompleted) {
    return cardContent
  }

  return (
    <Link href={`/homework/${homework.id}`} className="block">
      {cardContent}
    </Link>
  )
}
