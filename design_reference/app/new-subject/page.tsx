import { Navigation } from '@/components/navigation'
import { NewSubjectWizard } from '@/components/new-subject-wizard'

export default function NewSubjectPage() {
  return (
    <div className="min-h-screen bg-background">
      <Navigation />
      
      <main className="mx-auto max-w-3xl px-6 py-10">
        <NewSubjectWizard />
      </main>
    </div>
  )
}
