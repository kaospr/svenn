import { Subject, Homework, UserStats, LessonContent } from './types'

export const mockSubjects: Subject[] = [
  {
    id: '1',
    title: 'Advanced Mathematics',
    description: 'Calculus, linear algebra, and differential equations',
    goals: [
      { id: '1', text: 'Master integration techniques', completed: true },
      { id: '2', text: 'Understand matrix operations', completed: false },
      { id: '3', text: 'Solve differential equations', completed: false },
    ],
    skillLevel: 'intermediate',
    sessionDuration: 45,
    sessionFrequency: 'daily',
    learningStyle: 'visual',
    createdAt: new Date('2024-01-15'),
    progress: 65,
  },
  {
    id: '2',
    title: 'Creative Writing',
    description: 'Fiction writing, storytelling, and narrative techniques',
    goals: [
      { id: '4', text: 'Complete first short story', completed: true },
      { id: '5', text: 'Develop character voice', completed: true },
      { id: '6', text: 'Write a novella', completed: false },
    ],
    skillLevel: 'beginner',
    sessionDuration: 30,
    sessionFrequency: 'weekly',
    learningStyle: 'reading',
    createdAt: new Date('2024-02-01'),
    progress: 40,
  },
  {
    id: '3',
    title: 'Spanish Language',
    description: 'Conversational Spanish and grammar fundamentals',
    goals: [
      { id: '7', text: 'Learn 500 vocabulary words', completed: false },
      { id: '8', text: 'Hold a 5-minute conversation', completed: false },
    ],
    skillLevel: 'beginner',
    sessionDuration: 20,
    sessionFrequency: 'daily',
    learningStyle: 'auditory',
    createdAt: new Date('2024-03-01'),
    progress: 25,
  },
]

export const mockHomework: Homework[] = [
  {
    id: '1',
    subjectId: '1',
    subjectTitle: 'Advanced Mathematics',
    title: 'Integration Practice Set',
    description: 'Complete problems 1-20 on integration by parts',
    dueDate: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000), // 2 days from now
    progress: 30,
  },
  {
    id: '2',
    subjectId: '2',
    subjectTitle: 'Creative Writing',
    title: 'Character Development Exercise',
    description: 'Write a 500-word character backstory',
    dueDate: new Date(Date.now() + 5 * 24 * 60 * 60 * 1000), // 5 days from now
    progress: 0,
  },
  {
    id: '3',
    subjectId: '3',
    subjectTitle: 'Spanish Language',
    title: 'Vocabulary Quiz Preparation',
    description: 'Review and memorize this week\'s vocabulary list',
    dueDate: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000), // 1 day from now
    progress: 60,
  },
  {
    id: '4',
    subjectId: '1',
    subjectTitle: 'Advanced Mathematics',
    title: 'Matrix Operations Worksheet',
    description: 'Solve matrix multiplication and determinant problems',
    dueDate: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000), // 3 days ago (completed)
    completedAt: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000),
    progress: 100,
  },
  {
    id: '5',
    subjectId: '2',
    subjectTitle: 'Creative Writing',
    title: 'Short Story Draft',
    description: 'Complete first draft of assigned short story',
    dueDate: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000), // 7 days ago (completed)
    completedAt: new Date(Date.now() - 6 * 24 * 60 * 60 * 1000),
    progress: 100,
  },
  {
    id: '6',
    subjectId: '3',
    subjectTitle: 'Spanish Language',
    title: 'Basic Greetings Practice',
    description: 'Practice common greetings and introductions',
    dueDate: new Date(Date.now() - 10 * 24 * 60 * 60 * 1000), // 10 days ago (completed)
    completedAt: new Date(Date.now() - 10 * 24 * 60 * 60 * 1000),
    progress: 100,
  },
]

export const mockUserStats: UserStats = {
  totalSubjects: 3,
  completedTasks: 12,
  totalTimeInvested: 1840, // in minutes (~30 hours)
  currentStreak: 7,
  goalsAchieved: 4,
  totalGoals: 8,
}

export const mockLessonContents: Record<string, LessonContent> = {
  '1': {
    homeworkId: '1',
    sections: [
      {
        id: 's1',
        title: 'Introduction to Integration by Parts',
        content: `Integration by parts is a powerful technique used to integrate products of functions. It is derived from the product rule of differentiation and is particularly useful when dealing with integrals involving products of algebraic and transcendental functions.

The formula for integration by parts is:

∫ u dv = uv − ∫ v du

This formula allows us to transform a difficult integral into a simpler one by carefully choosing which part of the integrand to differentiate (u) and which to integrate (dv).`,
        keyPoints: [
          'Integration by parts comes from the product rule',
          'The formula is ∫ u dv = uv − ∫ v du',
          'Choose u and dv strategically to simplify the integral',
        ],
      },
      {
        id: 's2',
        title: 'Choosing u and dv: The LIATE Rule',
        content: `The success of integration by parts depends heavily on choosing the right u and dv. A helpful mnemonic is LIATE, which suggests the priority for choosing u:

L - Logarithmic functions (ln x, log x)
I - Inverse trigonometric functions (arcsin, arctan)
A - Algebraic functions (x², x³, polynomials)
T - Trigonometric functions (sin, cos, tan)
E - Exponential functions (eˣ, 2ˣ)

Choose u from the function that appears earliest in LIATE, and let dv be the remaining part of the integrand.`,
        keyPoints: [
          'LIATE helps determine which function to choose as u',
          'Functions earlier in LIATE are better choices for u',
          'The remaining part becomes dv',
        ],
      },
      {
        id: 's3',
        title: 'Example: Integrating x·eˣ',
        content: `Let us work through ∫ x·eˣ dx step by step.

Using LIATE: x is algebraic (A) and eˣ is exponential (E). Since A comes before E, we choose:
• u = x, so du = dx
• dv = eˣ dx, so v = eˣ

Applying the formula:
∫ x·eˣ dx = x·eˣ − ∫ eˣ dx
         = x·eˣ − eˣ + C
         = eˣ(x − 1) + C

You can verify this by differentiating the result.`,
        keyPoints: [
          'Apply LIATE to identify u = x and dv = eˣ dx',
          'Compute du and v before substituting',
          'Simplify the resulting integral',
        ],
      },
      {
        id: 's4',
        title: 'Repeated Integration by Parts',
        content: `Sometimes, one application of integration by parts is not enough. You may need to apply the technique multiple times.

For example, ∫ x²·eˣ dx requires two applications:

First application: u = x², dv = eˣ dx
∫ x²·eˣ dx = x²·eˣ − 2∫ x·eˣ dx

Second application (from our previous example):
= x²·eˣ − 2(x·eˣ − eˣ) + C
= x²·eˣ − 2x·eˣ + 2eˣ + C
= eˣ(x² − 2x + 2) + C

A tabular method can help organize repeated applications.`,
        keyPoints: [
          'Some integrals require multiple applications',
          'Keep track of signs carefully',
          'The tabular method can streamline calculations',
        ],
      },
      {
        id: 's5',
        title: 'Practice Problems Overview',
        content: `Now that you understand the fundamentals of integration by parts, you are ready to tackle the practice set. Remember these key strategies:

1. Always identify u and dv using LIATE before starting
2. Write out du and v explicitly
3. Apply the formula carefully, watching signs
4. Simplify your final answer
5. Verify by differentiation when possible

The practice problems progress from basic applications to more challenging integrals requiring repeated applications or combination with other techniques.`,
        keyPoints: [
          'Use LIATE consistently',
          'Write all steps explicitly',
          'Verify answers by differentiation',
          'Practice builds intuition for choosing u and dv',
        ],
      },
    ],
    quiz: [
      {
        id: 'q1',
        question: 'What does the LIATE rule help you determine?',
        options: [
          'The final answer to the integral',
          'Which function to choose as u',
          'Whether integration by parts is needed',
          'The value of the constant C',
        ],
        correctIndex: 1,
        explanation: 'LIATE is a mnemonic that helps you prioritize which function to choose as u in integration by parts. Functions appearing earlier in LIATE (Logarithmic, Inverse trig, Algebraic, Trigonometric, Exponential) are typically better choices for u.',
      },
      {
        id: 'q2',
        question: 'For ∫ x·cos(x) dx, using LIATE, what should u be?',
        options: ['cos(x)', 'x', 'x·cos(x)', 'sin(x)'],
        correctIndex: 1,
        explanation: 'Using LIATE, x is algebraic (A) and cos(x) is trigonometric (T). Since A comes before T, we choose u = x.',
      },
      {
        id: 'q3',
        question: 'What is the integration by parts formula?',
        options: [
          '∫ u dv = u + v − ∫ v du',
          '∫ u dv = uv − ∫ v du',
          '∫ u dv = uv + ∫ v du',
          '∫ u dv = u − v + ∫ v du',
        ],
        correctIndex: 1,
        explanation: 'The integration by parts formula is ∫ u dv = uv − ∫ v du. This is derived from the product rule of differentiation.',
      },
      {
        id: 'q4',
        question: 'What is the result of ∫ x·eˣ dx?',
        options: ['x·eˣ + C', 'eˣ(x + 1) + C', 'eˣ(x − 1) + C', 'x·eˣ − eˣ'],
        correctIndex: 2,
        explanation: 'Applying integration by parts with u = x and dv = eˣ dx: ∫ x·eˣ dx = x·eˣ − eˣ + C = eˣ(x − 1) + C',
      },
      {
        id: 'q5',
        question: 'When might you need to apply integration by parts more than once?',
        options: [
          'When the integral contains only exponentials',
          'When the integral has a higher-degree polynomial multiplied by eˣ or trig functions',
          'Never - one application is always sufficient',
          'When using the LIATE rule',
        ],
        correctIndex: 1,
        explanation: 'When you have a polynomial of degree n multiplied by an exponential or trigonometric function, you typically need n applications of integration by parts to fully evaluate the integral.',
      },
    ],
  },
  '2': {
    homeworkId: '2',
    sections: [
      {
        id: 's1',
        title: 'Why Character Backstory Matters',
        content: `A character backstory is the history that shapes who your character is before your story begins. It encompasses their experiences, relationships, traumas, triumphs, and formative moments.

While readers may never see most of the backstory directly, it informs every decision your character makes. A well-developed backstory creates:
• Consistent behavior and reactions
• Authentic emotional responses
• Natural motivations and goals
• Believable relationships with other characters`,
        keyPoints: [
          'Backstory shapes character behavior',
          'Most backstory stays "off-page"',
          'It creates consistency and authenticity',
        ],
      },
      {
        id: 's2',
        title: 'Key Elements of Backstory',
        content: `When developing a character backstory, consider these essential elements:

Family and Upbringing: Who raised them? What values were instilled? What was their childhood like?

Defining Moments: What pivotal events shaped them? These could be positive (a mentor's encouragement) or negative (a betrayal or loss).

Skills and Education: How did they learn what they know? Who taught them?

Relationships: Who are the important people in their past? How did these relationships end or evolve?

Secrets and Regrets: What do they hide from others? What would they do differently?`,
        keyPoints: [
          'Family shapes core values',
          'Defining moments create turning points',
          'Past relationships influence present behavior',
          'Secrets add depth and tension',
        ],
      },
      {
        id: 's3',
        title: 'The Wound and the Want',
        content: `Two powerful concepts in character development are the "wound" and the "want":

The Wound is a past hurt that still affects your character. It might be abandonment, failure, loss, or betrayal. This wound creates their fears and defense mechanisms.

The Want is what your character believes will heal their wound or make them happy. It drives their external goals in the story.

However, the want is often not what the character truly needs. The gap between want and need creates compelling character arcs. A character might want revenge but need forgiveness, or want isolation but need connection.`,
        keyPoints: [
          'The wound is emotional baggage from the past',
          'The want drives external goals',
          'Want vs. need creates character arc potential',
        ],
      },
      {
        id: 's4',
        title: 'Show, Don\'t Dump',
        content: `A common mistake is "info-dumping" backstory—telling readers everything at once. Instead, reveal backstory gradually through:

Action and Reaction: Show how past experiences affect present choices. A character who was betrayed might struggle to trust.

Dialogue: Let backstory emerge naturally in conversation, often in fragments or allusions.

Objects and Places: Use meaningful items or locations to trigger memories.

Contrast: Show how the character has changed—or hasn't—from who they used to be.

Remember: backstory should serve the current story. Only reveal what's relevant to the present narrative.`,
        keyPoints: [
          'Avoid info-dumping',
          'Reveal backstory through action and dialogue',
          'Use objects as emotional triggers',
          'Only reveal what serves the current story',
        ],
      },
    ],
    quiz: [
      {
        id: 'q1',
        question: 'What is the primary purpose of character backstory?',
        options: [
          'To fill pages in your manuscript',
          'To show off your worldbuilding',
          'To inform character behavior and create authenticity',
          'To confuse readers with complex history',
        ],
        correctIndex: 2,
        explanation: 'Character backstory informs behavior, creates consistency, and makes characters feel authentic. It shapes how they react to events in the present story.',
      },
      {
        id: 'q2',
        question: 'What is a character\'s "wound"?',
        options: [
          'A physical injury',
          'A past hurt that still affects them',
          'Their main goal in the story',
          'Their secret power',
        ],
        correctIndex: 1,
        explanation: 'The wound is emotional baggage from the past—a hurt that still influences the character\'s fears, behaviors, and defense mechanisms.',
      },
      {
        id: 'q3',
        question: 'What is "info-dumping"?',
        options: [
          'Revealing backstory gradually',
          'Using dialogue to share history',
          'Telling readers everything at once',
          'Hiding important information',
        ],
        correctIndex: 2,
        explanation: 'Info-dumping is when a writer reveals large amounts of backstory all at once, which can bore or overwhelm readers. It\'s better to reveal backstory gradually.',
      },
      {
        id: 'q4',
        question: 'Which is the best way to reveal backstory?',
        options: [
          'A long paragraph of explanation',
          'Through character actions and reactions',
          'In the first chapter, before the story starts',
          'Through a detailed appendix',
        ],
        correctIndex: 1,
        explanation: 'Showing backstory through action, reaction, and dialogue keeps readers engaged and makes the information feel natural and relevant.',
      },
    ],
  },
  '3': {
    homeworkId: '3',
    sections: [
      {
        id: 's1',
        title: 'This Week\'s Vocabulary Theme: Daily Routines',
        content: `This week we focus on vocabulary related to daily routines. These words will help you describe your typical day in Spanish.

Despertarse - to wake up
Levantarse - to get up
Ducharse - to shower
Vestirse - to get dressed
Desayunar - to have breakfast
Almorzar - to have lunch
Cenar - to have dinner
Acostarse - to go to bed

Notice that many of these verbs are reflexive (end in -se), meaning the action is done to oneself.`,
        keyPoints: [
          'Reflexive verbs end in -se',
          'These verbs describe daily activities',
          'Focus on pronunciation and conjugation',
        ],
      },
      {
        id: 's2',
        title: 'Conjugating Reflexive Verbs',
        content: `Reflexive verbs require reflexive pronouns that match the subject:

Me (I/myself) - Yo me despierto
Te (you/yourself) - Tú te despiertas
Se (he/she/yourself formal) - Él/Ella/Usted se despierta
Nos (we/ourselves) - Nosotros nos despertamos
Se (they/yourselves) - Ellos/Ustedes se despiertan

Example sentence: "Me levanto a las siete de la mañana."
(I get up at seven in the morning.)

The reflexive pronoun goes before the conjugated verb.`,
        keyPoints: [
          'Reflexive pronouns: me, te, se, nos, se',
          'Pronouns match the subject',
          'Pronoun goes before the verb',
        ],
      },
      {
        id: 's3',
        title: 'Time Expressions',
        content: `To describe when you do activities, use these time expressions:

Por la mañana - in the morning
Por la tarde - in the afternoon
Por la noche - at night

A las + time - at (specific time)
A las ocho - at eight o'clock
A las dos y media - at half past two

Antes de + infinitive - before doing something
Después de + infinitive - after doing something

Example: "Desayuno a las ocho, después de ducharme."
(I have breakfast at eight, after showering.)`,
        keyPoints: [
          'Por la mañana/tarde/noche for general times',
          'A las + number for specific times',
          'Antes de / después de for sequence',
        ],
      },
      {
        id: 's4',
        title: 'Putting It All Together',
        content: `Let us describe a complete morning routine:

"Me despierto a las seis y media. Me levanto y me ducho. Después de ducharme, me visto. Desayuno a las siete con mi familia. A las siete y media, salgo de casa."

Translation: I wake up at 6:30. I get up and shower. After showering, I get dressed. I have breakfast at 7:00 with my family. At 7:30, I leave the house.

Practice writing your own routine using these patterns.`,
        keyPoints: [
          'Combine reflexive verbs with time expressions',
          'Use connecting words: y, después de, a las',
          'Practice describing your actual routine',
        ],
      },
    ],
    quiz: [
      {
        id: 'q1',
        question: 'What does "levantarse" mean?',
        options: ['to shower', 'to get up', 'to eat', 'to sleep'],
        correctIndex: 1,
        explanation: 'Levantarse means "to get up." It\'s a reflexive verb describing the action of getting out of bed.',
      },
      {
        id: 'q2',
        question: 'Which reflexive pronoun is used with "yo"?',
        options: ['te', 'se', 'me', 'nos'],
        correctIndex: 2,
        explanation: 'The reflexive pronoun for "yo" (I) is "me." Example: Yo me despierto (I wake up).',
      },
      {
        id: 'q3',
        question: 'How do you say "at eight o\'clock" in Spanish?',
        options: ['en las ocho', 'a las ocho', 'por las ocho', 'de las ocho'],
        correctIndex: 1,
        explanation: '"A las ocho" is the correct way to say "at eight o\'clock." Use "a las" followed by the time.',
      },
      {
        id: 'q4',
        question: 'What does "por la mañana" mean?',
        options: ['tomorrow', 'in the morning', 'at night', 'in the afternoon'],
        correctIndex: 1,
        explanation: '"Por la mañana" means "in the morning." It\'s used to describe when something happens in general morning time.',
      },
      {
        id: 'q5',
        question: 'Complete: "Ella ___ a las diez."',
        options: ['me acuesta', 'te acuestas', 'se acuesta', 'nos acostamos'],
        correctIndex: 2,
        explanation: 'For "ella" (she), we use the reflexive pronoun "se": Ella se acuesta (She goes to bed).',
      },
    ],
  },
}

export function getLessonContent(homeworkId: string): LessonContent | undefined {
  return mockLessonContents[homeworkId]
}
