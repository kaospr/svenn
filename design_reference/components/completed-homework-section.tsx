'use client'

import { useState } from 'react'
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '@/components/ui/collapsible'
import { HomeworkCard } from '@/components/homework-card'
import { Homework } from '@/lib/types'
import { ChevronDown, CheckCircle } from 'lucide-react'
import { cn } from '@/lib/utils'

interface CompletedHomeworkSectionProps {
  homework: Homework[]
}

export function CompletedHomeworkSection({ homework }: CompletedHomeworkSectionProps) {
  const [isOpen, setIsOpen] = useState(false)

  if (homework.length === 0) return null

  return (
    <Collapsible open={isOpen} onOpenChange={setIsOpen} className="space-y-4">
      <CollapsibleTrigger className="group flex w-full items-center justify-between rounded-lg border border-border/60 bg-muted/30 px-5 py-4 text-left transition-all duration-200 hover:bg-muted/50 hover:border-border">
        <div className="flex items-center gap-3">
          <div className="flex h-8 w-8 items-center justify-center rounded-full bg-primary/10">
            <CheckCircle className="h-4 w-4 text-primary" />
          </div>
          <div>
            <h2 className="font-serif text-base font-semibold text-foreground">
              Completed
            </h2>
            <p className="text-sm text-muted-foreground">
              {homework.length} {homework.length === 1 ? 'task' : 'tasks'} finished
            </p>
          </div>
        </div>
        <ChevronDown 
          className={cn(
            'h-5 w-5 text-muted-foreground transition-transform duration-300',
            isOpen && 'rotate-180'
          )} 
        />
      </CollapsibleTrigger>
      
      <CollapsibleContent className="data-[state=open]:animate-in data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=open]:fade-in-0 data-[state=closed]:slide-out-to-top-2 data-[state=open]:slide-in-from-top-2">
        <div className="space-y-3 pt-1">
          {homework.map((hw) => (
            <HomeworkCard key={hw.id} homework={hw} isCompleted />
          ))}
        </div>
      </CollapsibleContent>
    </Collapsible>
  )
}
