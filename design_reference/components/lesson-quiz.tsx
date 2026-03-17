'use client'

import { useState } from 'react'
import { QuizQuestion } from '@/lib/types'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { cn } from '@/lib/utils'
import { CheckCircle2, XCircle, Trophy, RotateCcw } from 'lucide-react'

interface LessonQuizProps {
  questions: QuizQuestion[]
  onComplete: (score: number, total: number) => void
}

export function LessonQuiz({ questions, onComplete }: LessonQuizProps) {
  const [currentQuestion, setCurrentQuestion] = useState(0)
  const [selectedAnswer, setSelectedAnswer] = useState<number | null>(null)
  const [showResult, setShowResult] = useState(false)
  const [correctAnswers, setCorrectAnswers] = useState(0)
  const [quizComplete, setQuizComplete] = useState(false)

  const question = questions[currentQuestion]
  const isCorrect = selectedAnswer === question.correctIndex

  const handleSelectAnswer = (index: number) => {
    if (showResult) return
    setSelectedAnswer(index)
  }

  const handleCheckAnswer = () => {
    if (selectedAnswer === null) return
    setShowResult(true)
    if (isCorrect) {
      setCorrectAnswers((prev) => prev + 1)
    }
  }

  const handleNextQuestion = () => {
    if (currentQuestion < questions.length - 1) {
      setCurrentQuestion((prev) => prev + 1)
      setSelectedAnswer(null)
      setShowResult(false)
    } else {
      setQuizComplete(true)
      onComplete(correctAnswers + (isCorrect ? 1 : 0), questions.length)
    }
  }

  const handleRetry = () => {
    setCurrentQuestion(0)
    setSelectedAnswer(null)
    setShowResult(false)
    setCorrectAnswers(0)
    setQuizComplete(false)
  }

  if (quizComplete) {
    const finalScore = correctAnswers
    const percentage = Math.round((finalScore / questions.length) * 100)
    const passed = percentage >= 70

    return (
      <div className="fade-in-up flex flex-col items-center justify-center py-12 text-center">
        <div
          className={cn(
            'mb-6 flex h-20 w-20 items-center justify-center rounded-full',
            passed ? 'bg-primary/10' : 'bg-destructive/10'
          )}
        >
          <Trophy className={cn('h-10 w-10', passed ? 'text-primary' : 'text-destructive')} />
        </div>

        <h2 className="font-serif text-2xl font-semibold text-foreground mb-2">Quiz Complete!</h2>

        <p className="text-muted-foreground mb-6">
          You scored{' '}
          <span className={cn('font-semibold', passed ? 'text-primary' : 'text-destructive')}>
            {finalScore} out of {questions.length}
          </span>{' '}
          ({percentage}%)
        </p>

        {passed ? (
          <p className="text-sm text-muted-foreground mb-8 max-w-md">
            Excellent work! You have demonstrated a solid understanding of the material. This lesson
            is now marked as complete.
          </p>
        ) : (
          <p className="text-sm text-muted-foreground mb-8 max-w-md">
            You need 70% or higher to complete this lesson. Review the material and try again.
          </p>
        )}

        {!passed && (
          <Button onClick={handleRetry} variant="outline" className="gap-2">
            <RotateCcw className="h-4 w-4" />
            Retry Quiz
          </Button>
        )}
      </div>
    )
  }

  return (
    <div className="fade-in-up space-y-6">
      <div className="flex items-center justify-between text-sm text-muted-foreground">
        <span className="font-medium">
          Question {currentQuestion + 1} of {questions.length}
        </span>
        <span>
          {correctAnswers} correct so far
        </span>
      </div>

      <h2 className="font-serif text-xl font-semibold text-foreground text-balance">
        {question.question}
      </h2>

      <div className="space-y-3">
        {question.options.map((option, idx) => {
          const isSelected = selectedAnswer === idx
          const isCorrectAnswer = idx === question.correctIndex

          return (
            <button
              key={idx}
              onClick={() => handleSelectAnswer(idx)}
              disabled={showResult}
              className={cn(
                'w-full rounded-lg border p-4 text-left transition-all',
                'hover:border-primary/40 hover:bg-primary/5',
                isSelected && !showResult && 'border-primary bg-primary/5',
                showResult && isCorrectAnswer && 'border-primary bg-primary/10',
                showResult && isSelected && !isCorrectAnswer && 'border-destructive bg-destructive/10',
                !showResult && !isSelected && 'border-border bg-card'
              )}
            >
              <div className="flex items-center gap-3">
                <span
                  className={cn(
                    'flex h-7 w-7 shrink-0 items-center justify-center rounded-full border text-sm font-medium',
                    isSelected && !showResult && 'border-primary bg-primary text-primary-foreground',
                    showResult && isCorrectAnswer && 'border-primary bg-primary text-primary-foreground',
                    showResult && isSelected && !isCorrectAnswer && 'border-destructive bg-destructive text-white',
                    !showResult && !isSelected && 'border-border bg-muted text-muted-foreground'
                  )}
                >
                  {showResult && isCorrectAnswer ? (
                    <CheckCircle2 className="h-4 w-4" />
                  ) : showResult && isSelected && !isCorrectAnswer ? (
                    <XCircle className="h-4 w-4" />
                  ) : (
                    String.fromCharCode(65 + idx)
                  )}
                </span>
                <span className={cn(
                  'text-sm',
                  showResult && isCorrectAnswer && 'font-medium text-primary',
                  showResult && isSelected && !isCorrectAnswer && 'text-destructive'
                )}>
                  {option}
                </span>
              </div>
            </button>
          )
        })}
      </div>

      {showResult && (
        <Card className={cn(
          'shadow-none',
          isCorrect ? 'border-primary/30 bg-primary/5' : 'border-destructive/30 bg-destructive/5'
        )}>
          <CardContent className="p-4">
            <div className="flex gap-3">
              {isCorrect ? (
                <CheckCircle2 className="h-5 w-5 shrink-0 text-primary mt-0.5" />
              ) : (
                <XCircle className="h-5 w-5 shrink-0 text-destructive mt-0.5" />
              )}
              <div>
                <p className={cn(
                  'font-medium mb-1',
                  isCorrect ? 'text-primary' : 'text-destructive'
                )}>
                  {isCorrect ? 'Correct!' : 'Not quite right'}
                </p>
                <p className="text-sm text-muted-foreground">
                  {question.explanation}
                </p>
              </div>
            </div>
          </CardContent>
        </Card>
      )}

      <div className="flex justify-end gap-3 pt-4">
        {!showResult ? (
          <Button onClick={handleCheckAnswer} disabled={selectedAnswer === null}>
            Check Answer
          </Button>
        ) : (
          <Button onClick={handleNextQuestion}>
            {currentQuestion < questions.length - 1 ? 'Next Question' : 'Finish Quiz'}
          </Button>
        )}
      </div>
    </div>
  )
}
