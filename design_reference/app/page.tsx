import { Navigation } from '@/components/navigation'
import { Footer } from '@/components/footer'
import { HomeworkCard } from '@/components/homework-card'
import { CompletedHomeworkSection } from '@/components/completed-homework-section'
import { Button } from '@/components/ui/button'
import { mockHomework } from '@/lib/mock-data'
import { Plus, BookOpenCheck } from 'lucide-react'
import Link from 'next/link'

export default function DashboardPage() {
  // Sort homework by most recent due date
  const pendingHomework = mockHomework
    .filter((hw) => !hw.completedAt)
    .sort((a, b) => a.dueDate.getTime() - b.dueDate.getTime())

  const completedHomework = mockHomework
    .filter((hw) => hw.completedAt)
    .sort((a, b) => b.completedAt!.getTime() - a.completedAt!.getTime())

  return (
    <div className="flex min-h-screen flex-col bg-background">
      <Navigation />
      
      <main className="mx-auto max-w-3xl px-6 py-10">
        {/* Header Section */}
        <div className="mb-10 flex flex-col gap-6 sm:flex-row sm:items-end sm:justify-between">
          <div className="space-y-2">
            <h1 className="font-serif text-3xl font-bold tracking-tight text-foreground sm:text-4xl text-balance">
              Your Learning Journey
            </h1>
            <p className="text-muted-foreground text-base leading-relaxed max-w-md">
              Stay focused on what matters. Complete your assignments and reach your learning goals.
            </p>
          </div>
          
          <Link href="/new-subject">
            <Button 
              size="lg"
              className="gap-2 shadow-sm font-medium"
            >
              <Plus className="h-4 w-4" />
              New Subject
            </Button>
          </Link>
        </div>

        {/* Pending Homework Section */}
        <section className="mb-10">
          <div className="mb-5 flex items-center gap-2">
            <h2 className="font-serif text-xl font-semibold text-foreground">
              Pending Tasks
            </h2>
            <span className="rounded-full bg-primary/10 px-2.5 py-0.5 text-xs font-medium text-primary">
              {pendingHomework.length}
            </span>
          </div>
          
          {pendingHomework.length > 0 ? (
            <div className="space-y-3">
              {pendingHomework.map((homework) => (
                <HomeworkCard key={homework.id} homework={homework} />
              ))}
            </div>
          ) : (
            <div className="flex flex-col items-center justify-center rounded-xl border border-dashed border-border/60 bg-muted/20 py-16 text-center">
              <div className="mb-4 flex h-14 w-14 items-center justify-center rounded-full bg-primary/10">
                <BookOpenCheck className="h-7 w-7 text-primary" />
              </div>
              <h3 className="font-serif text-lg font-semibold text-foreground mb-1">
                All caught up!
              </h3>
              <p className="text-sm text-muted-foreground max-w-xs">
                You have no pending assignments. Start a new subject to continue learning.
              </p>
            </div>
          )}
        </section>

        {/* Completed Homework Section */}
        <section>
          <CompletedHomeworkSection homework={completedHomework} />
        </section>
      </main>

      <Footer />
    </div>
  )
}
