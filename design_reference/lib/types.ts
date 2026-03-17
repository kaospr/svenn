export type LearningStyle = 'visual' | 'reading' | 'auditory' | 'hands-on'
export type SkillLevel = 'beginner' | 'intermediate' | 'advanced'
export type SessionFrequency = 'daily' | 'weekly' | 'bi-weekly' | 'monthly'

export interface LearningGoal {
  id: string
  text: string
  completed: boolean
}

export interface Subject {
  id: string
  title: string
  description: string
  goals: LearningGoal[]
  skillLevel: SkillLevel
  sessionDuration: number // in minutes
  sessionFrequency: SessionFrequency
  learningStyle: LearningStyle
  createdAt: Date
  progress: number // 0-100
}

export interface Homework {
  id: string
  subjectId: string
  subjectTitle: string
  title: string
  description: string
  dueDate: Date
  completedAt?: Date
  progress: number // 0-100
}

export interface UserStats {
  totalSubjects: number
  completedTasks: number
  totalTimeInvested: number // in minutes
  currentStreak: number // in days
  goalsAchieved: number
  totalGoals: number
}

export interface NewSubjectFormData {
  title: string
  description: string
  goals: string[]
  skillLevel: SkillLevel
  sessionDuration: number
  sessionFrequency: SessionFrequency
  learningStyle: LearningStyle
}

export interface LessonSection {
  id: string
  title: string
  content: string
  keyPoints: string[]
}

export interface QuizQuestion {
  id: string
  question: string
  options: string[]
  correctIndex: number
  explanation: string
}

export interface LessonContent {
  homeworkId: string
  sections: LessonSection[]
  quiz: QuizQuestion[]
}
