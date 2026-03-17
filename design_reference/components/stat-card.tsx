import { Card, CardContent } from '@/components/ui/card'
import { cn } from '@/lib/utils'
import { LucideIcon } from 'lucide-react'

interface StatCardProps {
  label: string
  value: string | number
  sublabel?: string
  icon: LucideIcon
  accentColor?: 'primary' | 'chart-2' | 'chart-3' | 'chart-4'
}

export function StatCard({ label, value, sublabel, icon: Icon, accentColor = 'primary' }: StatCardProps) {
  const colorClasses = {
    primary: 'bg-primary/10 text-primary',
    'chart-2': 'bg-chart-2/10 text-chart-2',
    'chart-3': 'bg-chart-3/10 text-chart-3',
    'chart-4': 'bg-chart-4/10 text-chart-4',
  }

  return (
    <Card className="border-border/60 bg-card/80 shadow-none transition-all duration-300 hover:border-border hover:shadow-sm">
      <CardContent className="p-5">
        <div className="flex items-start gap-4">
          <div className={cn('flex h-11 w-11 shrink-0 items-center justify-center rounded-lg', colorClasses[accentColor])}>
            <Icon className="h-5 w-5" />
          </div>
          <div className="flex-1 min-w-0">
            <p className="text-sm text-muted-foreground mb-1">{label}</p>
            <p className="font-serif text-2xl font-bold text-foreground tabular-nums">
              {value}
            </p>
            {sublabel && (
              <p className="text-xs text-muted-foreground mt-0.5">{sublabel}</p>
            )}
          </div>
        </div>
      </CardContent>
    </Card>
  )
}
