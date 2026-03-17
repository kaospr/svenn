'use client'

import { useState, use } from 'react'
import { useRouter } from 'next/navigation'
import Link from 'next/link'
import { Navigation } from '@/components/navigation'
import { Footer } from '@/components/footer'
import { LessonSection } from '@/components/lesson-section'
import { LessonQuiz } from '@/components/lesson-quiz'
import { Button } from '@/components/ui/button'
import { Progress } from '@/components/ui/progress'
import { Badge } from '@/components/ui/badge'
import { mockHomework, getLessonContent } from '@/lib/mock-data'
import { ArrowLeft, ArrowRight, BookOpen, GraduationCap, CheckCircle2 } from 'lucide-react'

export default function HomeworkPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = use(params)
  const router = useRouter()
  const homework = mockHomework.find((hw) => hw.id === id)
  const lessonContent = getLessonContent(id)

  const [currentSection, setCurrentSection] = useState(0)
  const [completedSections, setCompletedSections] = useState<Set<number>>(new Set())
  const [isInQuiz, setIsInQuiz] = useState(false)
  const [lessonComplete, setLessonComplete] = useState(false)

  if (!homework || !lessonContent) {
    return (
      <div className="flex min-h-screen flex-col bg-background">
        <Navigation />
        <main className="flex-1 flex items-center justify-center">
          <div className="text-center">
            <h1 className="font-serif text-2xl font-semibold text-foreground mb-2">
              Lesson Not Found
            </h1>
            <p className="text-muted-foreground mb-6">
              This homework does not have lesson content yet.
            </p>
            <Link href="/">
              <Button variant="outline">Return to Dashboard</Button>
            </Link>
          </div>
        </main>
        <Footer />
      </div>
    )
  }

  const totalSections = lessonContent.sections.length
  const progressPercentage = isInQuiz 
    ? 100 
    : Math.round((completedSections.size / totalSections) * 100)

  const handleNextSection = () => {
    setCompletedSections((prev) => new Set([...prev, currentSection]))
    
    if (currentSection < totalSections - 1) {
      setCurrentSection((prev) => prev + 1)
    } else {
      setIsInQuiz(true)
    }
  }

  const handlePreviousSection = () => {
    if (isInQuiz) {
      setIsInQuiz(false)
    } else if (currentSection > 0) {
      setCurrentSection((prev) => prev - 1)
    }
  }

  const handleQuizComplete = (score: number, total: number) => {
    const passed = (score / total) >= 0.7
    if (passed) {
      setLessonComplete(true)
    }
  }

  const handleReturnToDashboard = () => {
    router.push('/')
  }

  return (
    <div className="flex min-h-screen flex-col bg-background">
      <Navigation />

      <main className="flex-1">
        {/* Header with progress */}
        <div className="border-b border-border/60 bg-card/50">
          <div className="mx-auto max-w-3xl px-6 py-6">
            <div className="flex items-start justify-between gap-4 mb-4">
              <div className="space-y-1">
                <Badge 
                  variant="outline" 
                  className="border-primary/20 bg-primary/5 text-primary font-normal text-xs"
                >
                  {homework.subjectTitle}
                </Badge>
                <h1 className="font-serif text-2xl font-semibold text-foreground text-balance">
                  {homework.title}
                </h1>
                <p className="text-sm text-muted-foreground">{homework.description}</p>
              </div>
              <Link href="/">
                <Button variant="ghost" size="sm" className="text-muted-foreground">
                  <ArrowLeft className="mr-1.5 h-4 w-4" />
                  Exit
                </Button>
              </Link>
            </div>

            {/* Progress bar */}
            <div className="space-y-2">
              <div className="flex items-center justify-between text-sm">
                <div className="flex items-center gap-4">
                  <span className="flex items-center gap-1.5 text-muted-foreground">
                    <BookOpen className="h-4 w-4" />
                    {completedSections.size} of {totalSections} sections
                  </span>
                  {isInQuiz && (
                    <span className="flex items-center gap-1.5 text-primary font-medium">
                      <GraduationCap className="h-4 w-4" />
                      Quiz
                    </span>
                  )}
                </div>
                <span className="text-muted-foreground font-medium tabular-nums">
                  {progressPercentage}%
                </span>
              </div>
              <Progress value={progressPercentage} className="h-2" />
            </div>
          </div>
        </div>

        {/* Content area */}
        <div className="mx-auto max-w-3xl px-6 py-8">
          {lessonComplete ? (
            <div className="fade-in-up flex flex-col items-center justify-center py-12 text-center">
              <div className="mb-6 flex h-20 w-20 items-center justify-center rounded-full bg-primary/10">
                <CheckCircle2 className="h-10 w-10 text-primary" />
              </div>
              <h2 className="font-serif text-2xl font-semibold text-foreground mb-2">
                Lesson Complete!
              </h2>
              <p className="text-muted-foreground mb-8 max-w-md">
                Congratulations! You have successfully completed this lesson and passed the quiz.
                Your progress has been saved.
              </p>
              <Button onClick={handleReturnToDashboard}>
                Return to Dashboard
              </Button>
            </div>
          ) : isInQuiz ? (
            <LessonQuiz 
              questions={lessonContent.quiz} 
              onComplete={handleQuizComplete}
            />
          ) : (
            <LessonSection
              section={lessonContent.sections[currentSection]}
              sectionNumber={currentSection + 1}
              totalSections={totalSections}
            />
          )}

          {/* Navigation buttons */}
          {!lessonComplete && (
            <div className="flex items-center justify-between pt-8 mt-8 border-t border-border/60">
              <Button
                variant="ghost"
                onClick={handlePreviousSection}
                disabled={currentSection === 0 && !isInQuiz}
                className="gap-2"
              >
                <ArrowLeft className="h-4 w-4" />
                {isInQuiz ? 'Back to Lesson' : 'Previous'}
              </Button>

              {!isInQuiz && (
                <Button onClick={handleNextSection} className="gap-2">
                  {currentSection === totalSections - 1 ? 'Start Quiz' : 'Next Section'}
                  <ArrowRight className="h-4 w-4" />
                </Button>
              )}
            </div>
          )}

          {/* Section navigation dots */}
          {!lessonComplete && !isInQuiz && (
            <div className="flex items-center justify-center gap-2 pt-6">
              {lessonContent.sections.map((_, idx) => (
                <button
                  key={idx}
                  onClick={() => {
                    if (idx <= Math.max(...Array.from(completedSections), currentSection)) {
                      setCurrentSection(idx)
                    }
                  }}
                  disabled={idx > Math.max(...Array.from(completedSections), currentSection, 0)}
                  className={`h-2 w-2 rounded-full transition-all ${
                    idx === currentSection
                      ? 'bg-primary w-4'
                      : completedSections.has(idx)
                      ? 'bg-primary/40'
                      : 'bg-border'
                  }`}
                  aria-label={`Go to section ${idx + 1}`}
                />
              ))}
              <span className="mx-2 h-px w-4 bg-border" />
              <button
                onClick={() => {
                  if (completedSections.size === totalSections) {
                    setIsInQuiz(true)
                  }
                }}
                disabled={completedSections.size < totalSections}
                className={`h-2 w-2 rounded-full transition-all ${
                  isInQuiz ? 'bg-primary w-4' : 'bg-border'
                }`}
                aria-label="Go to quiz"
              />
            </div>
          )}
        </div>
      </main>

      <Footer />
    </div>
  )
}
