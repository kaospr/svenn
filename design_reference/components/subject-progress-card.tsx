import { Card, CardContent } from '@/components/ui/card'
import { Progress } from '@/components/ui/progress'
import { Badge } from '@/components/ui/badge'
import { Subject } from '@/lib/types'
import { Target, CheckCircle2 } from 'lucide-react'

interface SubjectProgressCardProps {
  subject: Subject
}

const learningStyleLabels: Record<string, string> = {
  visual: 'Visual',
  reading: 'Reading/Writing',
  auditory: 'Auditory',
  'hands-on': 'Hands-on',
}

export function SubjectProgressCard({ subject }: SubjectProgressCardProps) {
  const completedGoals = subject.goals.filter((g) => g.completed).length
  const totalGoals = subject.goals.length

  return (
    <Card className="border-border/60 bg-card/80 shadow-none transition-all duration-300 hover:border-border hover:shadow-sm">
      <CardContent className="p-5">
        <div className="space-y-4">
          <div className="flex items-start justify-between gap-4">
            <div className="flex-1 min-w-0">
              <div className="flex items-center gap-2 mb-1">
                <h3 className="font-serif text-lg font-semibold text-foreground truncate">
                  {subject.title}
                </h3>
              </div>
              <p className="text-sm text-muted-foreground line-clamp-2">
                {subject.description}
              </p>
            </div>
            <Badge 
              variant="outline" 
              className="shrink-0 border-primary/20 bg-primary/5 text-primary font-normal capitalize"
            >
              {subject.skillLevel}
            </Badge>
          </div>

          <div className="space-y-2">
            <div className="flex items-center justify-between text-sm">
              <span className="text-muted-foreground">Overall Progress</span>
              <span className="font-medium text-foreground tabular-nums">{subject.progress}%</span>
            </div>
            <Progress value={subject.progress} className="h-2" />
          </div>

          <div className="flex items-center justify-between pt-2 border-t border-border/40">
            <div className="flex items-center gap-1.5 text-sm text-muted-foreground">
              <Target className="h-3.5 w-3.5" />
              <span>{totalGoals} goals</span>
            </div>
            <div className="flex items-center gap-1.5 text-sm text-primary">
              <CheckCircle2 className="h-3.5 w-3.5" />
              <span>{completedGoals} completed</span>
            </div>
          </div>

          {/* Goals Preview */}
          <div className="space-y-2">
            {subject.goals.slice(0, 3).map((goal) => (
              <div
                key={goal.id}
                className="flex items-center gap-2 text-sm"
              >
                <div className={`h-1.5 w-1.5 rounded-full shrink-0 ${goal.completed ? 'bg-primary' : 'bg-muted-foreground/30'}`} />
                <span className={goal.completed ? 'text-muted-foreground line-through' : 'text-foreground'}>
                  {goal.text}
                </span>
              </div>
            ))}
            {subject.goals.length > 3 && (
              <p className="text-xs text-muted-foreground pl-3.5">
                +{subject.goals.length - 3} more goals
              </p>
            )}
          </div>

          <div className="flex items-center gap-4 pt-2 text-xs text-muted-foreground border-t border-border/40">
            <span>{subject.sessionDuration} min sessions</span>
            <span className="capitalize">{subject.sessionFrequency}</span>
            <span>{learningStyleLabels[subject.learningStyle]}</span>
          </div>
        </div>
      </CardContent>
    </Card>
  )
}
