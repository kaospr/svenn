import { Navigation } from '@/components/navigation'
import { Footer } from '@/components/footer'
import { StatCard } from '@/components/stat-card'
import { SubjectProgressCard } from '@/components/subject-progress-card'
import { Progress } from '@/components/ui/progress'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { mockSubjects, mockUserStats } from '@/lib/mock-data'
import { BookOpen, CheckSquare, Clock, Flame, Target, Trophy } from 'lucide-react'

function formatTime(minutes: number): string {
  const hours = Math.floor(minutes / 60)
  const mins = minutes % 60
  if (hours === 0) return `${mins}m`
  if (mins === 0) return `${hours}h`
  return `${hours}h ${mins}m`
}

export default function ProfilePage() {
  const goalProgress = Math.round((mockUserStats.goalsAchieved / mockUserStats.totalGoals) * 100)

  return (
    <div className="flex min-h-screen flex-col bg-background">
      <Navigation />
      
      <main className="mx-auto max-w-3xl px-6 py-10">
        {/* Header Section */}
        <div className="mb-10">
          <div className="flex items-center gap-4 mb-3">
            <div className="flex h-16 w-16 items-center justify-center rounded-full bg-primary/10">
              <span className="font-serif text-2xl font-bold text-primary">L</span>
            </div>
            <div>
              <h1 className="font-serif text-3xl font-bold tracking-tight text-foreground">
                Learner Profile
              </h1>
              <p className="text-muted-foreground">
                Track your progress and celebrate your achievements
              </p>
            </div>
          </div>
        </div>

        {/* Stats Grid */}
        <section className="mb-10">
          <h2 className="font-serif text-xl font-semibold text-foreground mb-5">
            Learning Statistics
          </h2>
          <div className="grid grid-cols-2 gap-4">
            <StatCard
              label="Active Subjects"
              value={mockUserStats.totalSubjects}
              icon={BookOpen}
              accentColor="primary"
            />
            <StatCard
              label="Completed Tasks"
              value={mockUserStats.completedTasks}
              icon={CheckSquare}
              accentColor="chart-2"
            />
            <StatCard
              label="Time Invested"
              value={formatTime(mockUserStats.totalTimeInvested)}
              sublabel="Total study time"
              icon={Clock}
              accentColor="chart-3"
            />
            <StatCard
              label="Current Streak"
              value={`${mockUserStats.currentStreak} days`}
              sublabel="Keep it up!"
              icon={Flame}
              accentColor="chart-4"
            />
          </div>
        </section>

        {/* Goal Achievement */}
        <section className="mb-10">
          <Card className="border-border/60 bg-card/80 shadow-none">
            <CardHeader className="pb-4">
              <div className="flex items-center gap-3">
                <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-primary/10">
                  <Trophy className="h-5 w-5 text-primary" />
                </div>
                <div>
                  <CardTitle className="font-serif text-lg">Goal Achievement</CardTitle>
                  <p className="text-sm text-muted-foreground">
                    {mockUserStats.goalsAchieved} of {mockUserStats.totalGoals} goals completed
                  </p>
                </div>
              </div>
            </CardHeader>
            <CardContent>
              <div className="space-y-3">
                <div className="flex items-center justify-between text-sm">
                  <span className="text-muted-foreground">Overall progress</span>
                  <span className="font-semibold text-foreground tabular-nums">{goalProgress}%</span>
                </div>
                <Progress value={goalProgress} className="h-3" />
                <p className="text-sm text-muted-foreground pt-2">
                  {mockUserStats.totalGoals - mockUserStats.goalsAchieved > 0
                    ? `${mockUserStats.totalGoals - mockUserStats.goalsAchieved} goals remaining across all subjects`
                    : 'All goals completed! Time to set new ones.'}
                </p>
              </div>
            </CardContent>
          </Card>
        </section>

        {/* Current Subjects */}
        <section>
          <div className="flex items-center justify-between mb-5">
            <h2 className="font-serif text-xl font-semibold text-foreground">
              Your Subjects
            </h2>
            <div className="flex items-center gap-1.5 text-sm text-muted-foreground">
              <Target className="h-4 w-4" />
              <span>{mockSubjects.length} active</span>
            </div>
          </div>
          <div className="space-y-4">
            {mockSubjects.map((subject) => (
              <SubjectProgressCard key={subject.id} subject={subject} />
            ))}
          </div>
        </section>
      </main>

      <Footer />
    </div>
  )
}
