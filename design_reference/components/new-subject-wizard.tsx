'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Textarea } from '@/components/ui/textarea'
import { Slider } from '@/components/ui/slider'
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select'
import { cn } from '@/lib/utils'
import {
  ArrowLeft,
  ArrowRight,
  Check,
  Plus,
  X,
  Eye,
  BookOpen,
  Headphones,
  Hand,
  Target,
  GraduationCap,
  Clock,
  Sparkles,
} from 'lucide-react'
import type { LearningStyle, SkillLevel, SessionFrequency, NewSubjectFormData } from '@/lib/types'

const TOTAL_STEPS = 5

const learningStyles: { value: LearningStyle; label: string; description: string; icon: typeof Eye }[] = [
  { value: 'visual', label: 'Visual', description: 'Learn through images, diagrams, and videos', icon: Eye },
  { value: 'reading', label: 'Reading/Writing', description: 'Learn through text and written notes', icon: BookOpen },
  { value: 'auditory', label: 'Auditory', description: 'Learn through listening and discussion', icon: Headphones },
  { value: 'hands-on', label: 'Hands-on', description: 'Learn through practice and experimentation', icon: Hand },
]

const skillLevelLabels: Record<number, { label: string; description: string }> = {
  0: { label: 'Beginner', description: 'New to this subject' },
  50: { label: 'Intermediate', description: 'Some experience' },
  100: { label: 'Advanced', description: 'Significant knowledge' },
}

const sessionDurations = [
  { value: 15, label: '15 minutes' },
  { value: 30, label: '30 minutes' },
  { value: 45, label: '45 minutes' },
  { value: 60, label: '1 hour' },
  { value: 90, label: '1.5 hours' },
]

const sessionFrequencies: { value: SessionFrequency; label: string }[] = [
  { value: 'daily', label: 'Daily' },
  { value: 'weekly', label: 'Weekly' },
  { value: 'bi-weekly', label: 'Bi-weekly' },
  { value: 'monthly', label: 'Monthly' },
]

function StepIndicator({ currentStep, totalSteps }: { currentStep: number; totalSteps: number }) {
  return (
    <div className="flex items-center justify-center gap-2 mb-8">
      {Array.from({ length: totalSteps }, (_, i) => (
        <div key={i} className="flex items-center">
          <div
            className={cn(
              'flex h-8 w-8 items-center justify-center rounded-full text-sm font-medium transition-all duration-300',
              i + 1 === currentStep
                ? 'bg-primary text-primary-foreground shadow-md'
                : i + 1 < currentStep
                  ? 'bg-primary/20 text-primary'
                  : 'bg-muted text-muted-foreground'
            )}
          >
            {i + 1 < currentStep ? (
              <Check className="h-4 w-4" />
            ) : (
              i + 1
            )}
          </div>
          {i < totalSteps - 1 && (
            <div
              className={cn(
                'h-0.5 w-8 transition-colors duration-300',
                i + 1 < currentStep ? 'bg-primary/40' : 'bg-muted'
              )}
            />
          )}
        </div>
      ))}
    </div>
  )
}

export function NewSubjectWizard() {
  const router = useRouter()
  const [step, setStep] = useState(1)
  const [formData, setFormData] = useState<NewSubjectFormData>({
    title: '',
    description: '',
    goals: [''],
    skillLevel: 'beginner',
    sessionDuration: 30,
    sessionFrequency: 'weekly',
    learningStyle: 'visual',
  })
  const [skillSlider, setSkillSlider] = useState(0)

  const updateField = <K extends keyof NewSubjectFormData>(
    field: K,
    value: NewSubjectFormData[K]
  ) => {
    setFormData((prev) => ({ ...prev, [field]: value }))
  }

  const addGoal = () => {
    setFormData((prev) => ({ ...prev, goals: [...prev.goals, ''] }))
  }

  const removeGoal = (index: number) => {
    setFormData((prev) => ({
      ...prev,
      goals: prev.goals.filter((_, i) => i !== index),
    }))
  }

  const updateGoal = (index: number, value: string) => {
    setFormData((prev) => ({
      ...prev,
      goals: prev.goals.map((goal, i) => (i === index ? value : goal)),
    }))
  }

  const handleSkillChange = (value: number[]) => {
    const sliderValue = value[0]
    setSkillSlider(sliderValue)
    
    let level: SkillLevel = 'beginner'
    if (sliderValue >= 66) level = 'advanced'
    else if (sliderValue >= 33) level = 'intermediate'
    
    updateField('skillLevel', level)
  }

  const getSkillLabel = () => {
    if (skillSlider >= 66) return skillLevelLabels[100]
    if (skillSlider >= 33) return skillLevelLabels[50]
    return skillLevelLabels[0]
  }

  const canProceed = () => {
    switch (step) {
      case 1:
        return formData.title.trim().length > 0
      case 2:
        return formData.goals.some((g) => g.trim().length > 0)
      case 3:
      case 4:
        return true
      default:
        return true
    }
  }

  const handleSubmit = () => {
    // In a real app, this would save to a database
    router.push('/')
  }

  const stepTitles = [
    { title: 'Subject Information', subtitle: 'What would you like to learn?', icon: GraduationCap },
    { title: 'Learning Goals', subtitle: 'Define what you want to achieve', icon: Target },
    { title: 'Skill & Pace', subtitle: 'Set your current level and study rhythm', icon: Clock },
    { title: 'Learning Style', subtitle: 'How do you learn best?', icon: Sparkles },
    { title: 'Review & Confirm', subtitle: 'Everything looks good?', icon: Check },
  ]

  const currentStepInfo = stepTitles[step - 1]
  const StepIcon = currentStepInfo.icon

  return (
    <div className="w-full max-w-2xl mx-auto">
      <StepIndicator currentStep={step} totalSteps={TOTAL_STEPS} />

      <Card className="border-border/60 bg-card/80 shadow-sm">
        <CardContent className="p-8">
          {/* Step Header */}
          <div className="mb-8 text-center">
            <div className="mb-4 mx-auto flex h-14 w-14 items-center justify-center rounded-full bg-primary/10">
              <StepIcon className="h-7 w-7 text-primary" />
            </div>
            <h2 className="font-serif text-2xl font-bold text-foreground mb-1">
              {currentStepInfo.title}
            </h2>
            <p className="text-muted-foreground">
              {currentStepInfo.subtitle}
            </p>
          </div>

          {/* Step Content */}
          <div className="min-h-[280px]">
            {step === 1 && (
              <div className="space-y-6 animate-in fade-in duration-300">
                <div className="space-y-2">
                  <label className="text-sm font-medium text-foreground">
                    Subject Title
                  </label>
                  <Input
                    placeholder="e.g., Advanced Mathematics, Spanish Language"
                    value={formData.title}
                    onChange={(e) => updateField('title', e.target.value)}
                    className="h-12 text-base"
                  />
                </div>
                <div className="space-y-2">
                  <label className="text-sm font-medium text-foreground">
                    Description
                    <span className="text-muted-foreground font-normal ml-1">(optional)</span>
                  </label>
                  <Textarea
                    placeholder="Describe what topics you'll cover, your motivation, or any notes..."
                    value={formData.description}
                    onChange={(e) => updateField('description', e.target.value)}
                    rows={4}
                    className="resize-none text-base"
                  />
                </div>
              </div>
            )}

            {step === 2 && (
              <div className="space-y-4 animate-in fade-in duration-300">
                <div className="space-y-3">
                  {formData.goals.map((goal, index) => (
                    <div key={index} className="flex items-center gap-2">
                      <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-primary/10 text-sm font-medium text-primary">
                        {index + 1}
                      </div>
                      <Input
                        placeholder="Enter a learning goal..."
                        value={goal}
                        onChange={(e) => updateGoal(index, e.target.value)}
                        className="h-11"
                      />
                      {formData.goals.length > 1 && (
                        <Button
                          variant="ghost"
                          size="icon"
                          onClick={() => removeGoal(index)}
                          className="shrink-0 text-muted-foreground hover:text-destructive"
                        >
                          <X className="h-4 w-4" />
                        </Button>
                      )}
                    </div>
                  ))}
                </div>
                <Button
                  variant="outline"
                  onClick={addGoal}
                  className="w-full h-11 border-dashed"
                >
                  <Plus className="h-4 w-4 mr-2" />
                  Add another goal
                </Button>
              </div>
            )}

            {step === 3 && (
              <div className="space-y-8 animate-in fade-in duration-300">
                <div className="space-y-4">
                  <div className="flex items-center justify-between">
                    <label className="text-sm font-medium text-foreground">
                      Current Skill Level
                    </label>
                    <span className="text-sm font-semibold text-primary">
                      {getSkillLabel().label}
                    </span>
                  </div>
                  <Slider
                    value={[skillSlider]}
                    onValueChange={handleSkillChange}
                    max={100}
                    step={1}
                    className="py-2"
                  />
                  <p className="text-sm text-muted-foreground text-center">
                    {getSkillLabel().description}
                  </p>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div className="space-y-2">
                    <label className="text-sm font-medium text-foreground">
                      Session Duration
                    </label>
                    <Select
                      value={formData.sessionDuration.toString()}
                      onValueChange={(v) => updateField('sessionDuration', parseInt(v))}
                    >
                      <SelectTrigger className="h-11 w-full">
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        {sessionDurations.map((d) => (
                          <SelectItem key={d.value} value={d.value.toString()}>
                            {d.label}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>
                  <div className="space-y-2">
                    <label className="text-sm font-medium text-foreground">
                      Study Frequency
                    </label>
                    <Select
                      value={formData.sessionFrequency}
                      onValueChange={(v) => updateField('sessionFrequency', v as SessionFrequency)}
                    >
                      <SelectTrigger className="h-11 w-full">
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        {sessionFrequencies.map((f) => (
                          <SelectItem key={f.value} value={f.value}>
                            {f.label}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>
                </div>
              </div>
            )}

            {step === 4 && (
              <div className="grid grid-cols-2 gap-4 animate-in fade-in duration-300">
                {learningStyles.map((style) => {
                  const Icon = style.icon
                  const isSelected = formData.learningStyle === style.value
                  return (
                    <button
                      key={style.value}
                      onClick={() => updateField('learningStyle', style.value)}
                      className={cn(
                        'flex flex-col items-center gap-3 rounded-xl border-2 p-6 text-center transition-all duration-200',
                        isSelected
                          ? 'border-primary bg-primary/5 shadow-sm'
                          : 'border-border/60 bg-card hover:border-border hover:bg-muted/30'
                      )}
                    >
                      <div
                        className={cn(
                          'flex h-12 w-12 items-center justify-center rounded-full transition-colors',
                          isSelected ? 'bg-primary/15' : 'bg-muted'
                        )}
                      >
                        <Icon
                          className={cn(
                            'h-6 w-6 transition-colors',
                            isSelected ? 'text-primary' : 'text-muted-foreground'
                          )}
                        />
                      </div>
                      <div>
                        <h3
                          className={cn(
                            'font-serif font-semibold mb-1',
                            isSelected ? 'text-foreground' : 'text-foreground/80'
                          )}
                        >
                          {style.label}
                        </h3>
                        <p className="text-xs text-muted-foreground leading-relaxed">
                          {style.description}
                        </p>
                      </div>
                    </button>
                  )
                })}
              </div>
            )}

            {step === 5 && (
              <div className="space-y-6 animate-in fade-in duration-300">
                <div className="space-y-4">
                  <ReviewItem label="Subject" value={formData.title} />
                  {formData.description && (
                    <ReviewItem label="Description" value={formData.description} />
                  )}
                  <ReviewItem
                    label="Learning Goals"
                    value={formData.goals.filter((g) => g.trim()).join(', ')}
                  />
                  <ReviewItem
                    label="Skill Level"
                    value={formData.skillLevel.charAt(0).toUpperCase() + formData.skillLevel.slice(1)}
                  />
                  <ReviewItem
                    label="Session Duration"
                    value={sessionDurations.find((d) => d.value === formData.sessionDuration)?.label || ''}
                  />
                  <ReviewItem
                    label="Study Frequency"
                    value={sessionFrequencies.find((f) => f.value === formData.sessionFrequency)?.label || ''}
                  />
                  <ReviewItem
                    label="Learning Style"
                    value={learningStyles.find((s) => s.value === formData.learningStyle)?.label || ''}
                  />
                </div>
              </div>
            )}
          </div>

          {/* Navigation */}
          <div className="flex items-center justify-between mt-8 pt-6 border-t border-border/60">
            <Button
              variant="ghost"
              onClick={() => (step === 1 ? router.push('/') : setStep(step - 1))}
              className="gap-2"
            >
              <ArrowLeft className="h-4 w-4" />
              {step === 1 ? 'Cancel' : 'Back'}
            </Button>

            {step < TOTAL_STEPS ? (
              <Button
                onClick={() => setStep(step + 1)}
                disabled={!canProceed()}
                className="gap-2"
              >
                Continue
                <ArrowRight className="h-4 w-4" />
              </Button>
            ) : (
              <Button onClick={handleSubmit} className="gap-2">
                <Check className="h-4 w-4" />
                Create Subject
              </Button>
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

function ReviewItem({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex flex-col sm:flex-row sm:items-start gap-1 sm:gap-4 py-2 border-b border-border/40 last:border-0">
      <span className="text-sm text-muted-foreground min-w-32 shrink-0">
        {label}
      </span>
      <span className="text-sm font-medium text-foreground">
        {value}
      </span>
    </div>
  )
}
