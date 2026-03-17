import { BookOpen } from 'lucide-react'

export function Footer() {
  return (
    <footer className="border-t border-border/40 bg-muted/20 mt-auto">
      <div className="mx-auto max-w-3xl px-6 py-8">
        <div className="flex flex-col items-center gap-4 text-center">
          <div className="flex items-center gap-2">
            <div className="flex h-7 w-7 items-center justify-center rounded-md bg-primary/10">
              <BookOpen className="h-4 w-4 text-primary" />
            </div>
            <span className="font-serif text-base font-semibold text-foreground">
              Lumina
            </span>
          </div>
          <p className="text-sm text-muted-foreground max-w-md leading-relaxed">
            Your personal AI tutor for focused, distraction-free learning. 
            Set goals, track progress, and achieve mastery at your own pace.
          </p>
          <p className="text-xs text-muted-foreground/60">
            Designed for deep learning
          </p>
        </div>
      </div>
    </footer>
  )
}
