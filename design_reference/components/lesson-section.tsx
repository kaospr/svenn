'use client'

import { LessonSection as LessonSectionType } from '@/lib/types'
import { Card, CardContent } from '@/components/ui/card'
import { Lightbulb } from 'lucide-react'

interface LessonSectionProps {
  section: LessonSectionType
  sectionNumber: number
  totalSections: number
}

export function LessonSection({ section, sectionNumber, totalSections }: LessonSectionProps) {
  return (
    <div className="fade-in-up space-y-6">
      <div className="flex items-center justify-between text-sm text-muted-foreground">
        <span className="font-medium">
          Section {sectionNumber} of {totalSections}
        </span>
      </div>

      <div className="space-y-4">
        <h2 className="font-serif text-2xl font-semibold text-foreground text-balance">
          {section.title}
        </h2>

        <div className="prose prose-stone max-w-none">
          {section.content.split('\n\n').map((paragraph, idx) => (
            <p key={idx} className="text-foreground/90 leading-relaxed whitespace-pre-wrap">
              {paragraph}
            </p>
          ))}
        </div>
      </div>

      {section.keyPoints.length > 0 && (
        <Card className="border-primary/20 bg-primary/5 shadow-none">
          <CardContent className="p-5">
            <div className="flex gap-3">
              <Lightbulb className="h-5 w-5 shrink-0 text-primary mt-0.5" />
              <div className="space-y-2">
                <h4 className="font-serif font-semibold text-foreground">Key Points</h4>
                <ul className="space-y-1.5">
                  {section.keyPoints.map((point, idx) => (
                    <li key={idx} className="text-sm text-foreground/80 flex items-start gap-2">
                      <span className="text-primary mt-1">•</span>
                      {point}
                    </li>
                  ))}
                </ul>
              </div>
            </div>
          </CardContent>
        </Card>
      )}
    </div>
  )
}
