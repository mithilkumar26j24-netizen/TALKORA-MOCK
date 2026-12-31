import '../models/lesson.dart';

const List<Lesson> kLessons = [
  Lesson(
    id: 'everyday_small_talk',
    title: 'Warm Openings & Effortless Small Talk',
    subtitle: 'Move past awkward weather talk with genuine curiosity',
    category: LessonCategory.dailyLife,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 5,
    summary:
        'Great conversations start with noticing the shared moment, offering a small personal detail, and asking an easy open question.',
    xpReward: 50,
    steps: [
      LessonStep(
        title: 'Use the Notice–Share–Ask Rhythm',
        body:
            'Instead of hunting for a clever opener, react to what is already around you. Share one quick thought of your own so the question feels natural rather than like an interview.',
        takeaway: 'Observation + tiny self-share + easy question = effortless start.',
        comparison: PhraseComparison(
          insteadOf: 'So... what do you do for a living?',
          trySaying: 'That talk on urban parks was surprisingly engaging — what brought you to this event?',
          whyItWorks: 'Shared context feels relaxed and lets the other person pick what they want to share.',
        ),
        keyPhrases: [
          'What brought you here today?',
          'Have you tried anything good here lately?',
          'I always love hearing how people got into this.',
        ],
      ),
      LessonStep(
        title: 'Pick Follow-Ups That Unlock Stories',
        body:
            'Closed questions ("Did you like it?") invite one-word answers. Shift slightly toward how something felt, surprised them, or began.',
        takeaway: 'Swap "Did you..." for "What stood out..." or "How did that start?"',
        comparison: PhraseComparison(
          insteadOf: 'Did you have a good weekend?',
          trySaying: 'What was the highlight of your weekend?',
          whyItWorks: 'It gently steers the brain toward a favorite memory instead of a generic "Good, you?"',
        ),
        keyPhrases: [
          'What was the best part of that?',
          'What surprised you the most?',
          'How did you end up choosing that?',
        ],
      ),
      LessonStep(
        title: 'Exit Gracefully and Warmly',
        body:
            'Knowing how to close a conversation makes starting one far less stressful. Name one specific thing you enjoyed before stepping away.',
        takeaway: 'A warm close leaves people genuinely glad they met you.',
        keyPhrases: [
          'I really enjoyed hearing about your trip — I am going to grab some coffee, lovely chatting!',
          'Thanks for the recommendation. I hope you enjoy the rest of the evening!',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'You are waiting in line at a community workshop. Which opener feels warmest and easiest to answer?',
      options: [
        'Where do you live and where do you work?',
        'Looks like a great turnout today — what are you hoping to learn from this workshop?',
        'Do you like workshops?',
      ],
      correctIndex: 1,
      explanation: 'It uses shared context plus an open question that invites a relaxed, specific answer.',
    ),
  ),
  Lesson(
    id: 'listening_reflect_back',
    title: 'Active Listening & Reflecting Back',
    subtitle: 'Make people feel truly heard before you offer advice',
    category: LessonCategory.social,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 6,
    summary:
        'Most people do not want an instant fix — they want confirmation that you understood both the facts and the feeling behind what they shared.',
    xpReward: 50,
    steps: [
      LessonStep(
        title: 'Pause Before Fixing',
        body:
            'When someone shares a problem, our instinct is to jump in with solutions. Try waiting two beats and summarizing what matters most to them first.',
        takeaway: 'Understanding comes before problem-solving.',
        comparison: PhraseComparison(
          insteadOf: 'You should just tell your manager no and take a day off.',
          trySaying: 'It sounds like you have been carrying a huge load and barely have room to breathe. Want to vent, or brainstorm together?',
          whyItWorks: 'Asking whether they want empathy or advice shows deep respect and lowers defensiveness.',
        ),
        keyPhrases: [
          'It sounds like the hardest part is...',
          'If I am hearing you right, you are feeling...',
          'Would it help more to talk it through or brainstorm next steps?',
        ],
      ),
      LessonStep(
        title: 'Listen for the Word Underneath',
        body:
            'Notice repeated words or shifts in energy — those usually reveal the core concern. Paraphrase in your own words rather than echoing verbatim.',
        takeaway: 'Paraphrase the meaning and the emotion, not every word.',
        keyPhrases: [
          'What I am picking up is that fairness matters a lot to you here.',
          'No wonder that felt exhausting after everything else this week.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'A friend says: "I worked all weekend on this presentation and nobody asked a single question." What is the best first response?',
      options: [
        'Next time add a poll slide at the end.',
        'At least it means your slides were super clear!',
        'Ugh, after putting in a whole weekend, silence must have felt pretty deflating. How are you feeling about it?',
      ],
      correctIndex: 2,
      explanation: 'It validates the effort and emotion first instead of rushing past their disappointment.',
    ),
  ),
  Lesson(
    id: 'workplace_clear_requests',
    title: 'Making Clear, Confident Requests',
    subtitle: 'Ask for time, help, or deadlines without over-apologizing',
    category: LessonCategory.workplace,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 5,
    summary:
        'Replacing vague hints and excessive apologies with crisp, respectful requests saves everyone time and builds professional trust.',
    xpReward: 50,
    steps: [
      LessonStep(
        title: 'Lead With Context, Then the Ask',
        body:
            'State briefly why you are reaching out, make one specific request, and include a clear timeframe. People respond faster when the next step is unmistakable.',
        takeaway: 'Context + specific ask + timeframe = clarity.',
        comparison: PhraseComparison(
          insteadOf: 'Sorry to bother you, I was just wondering if maybe you could glance at this sometime?',
          trySaying: 'Thanks for flagging the launch date. Could you review page 2 by Thursday at 3 PM so we stay on track?',
          whyItWorks: 'Warmth stays high while eliminating guesswork and hesitant filler words.',
        ),
        keyPhrases: [
          'Could you share your feedback by...',
          'To keep this moving, would you be able to...',
          'Does that timeline feel realistic on your end?',
        ],
      ),
      LessonStep(
        title: 'Trade Apologies for Gratitude',
        body:
            'Instead of "Sorry for the delay" or "Sorry to ask," try "Thanks for your patience" or "I appreciate your help." It keeps the tone positive and confident.',
        takeaway: 'Gratitude energizes collaboration; unnecessary apologies drain authority.',
        comparison: PhraseComparison(
          insteadOf: 'Sorry I am so late replying to your email!',
          trySaying: 'Thanks for your patience — here are the details you asked for.',
          whyItWorks: 'It acknowledges the wait respectfully without putting yourself down.',
        ),
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which message is clearest and most professional?',
      options: [
        'Sorry to bug you but could we maybe touch base soon about the report?',
        'Hi Maya — could we spend 15 minutes tomorrow at 10 AM finalizing the Q2 numbers? Let me know if another slot works better.',
        'Need the report discussed asap.',
      ],
      correctIndex: 1,
      explanation: 'It is warm, specific, proposes a concrete time, and stays flexible.',
    ),
  ),
  Lesson(
    id: 'empathy_disagreements',
    title: 'Disagreeing Calmly Without Friction',
    subtitle: 'Hold your perspective while keeping the relationship strong',
    category: LessonCategory.social,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 7,
    summary:
        'You can challenge an idea clearly without challenging the person. Anchor first on shared goals, then share your view using "I" statements.',
    xpReward: 60,
    steps: [
      LessonStep(
        title: 'Find the Bridge Before the "But"',
        body:
            'The word "but" tends to erase everything before it. Try substituting "and" or explicitly naming the shared goal you both care about.',
        takeaway: 'Shared goal + "and here is another angle" lowers guard instantly.',
        comparison: PhraseComparison(
          insteadOf: 'That idea makes sense, but it will never work on our budget.',
          trySaying: 'I like how customer-focused that idea is. And I want to make sure we stay within budget — what if we tested a smaller version first?',
          whyItWorks: 'It preserves respect for their intent while addressing the real constraint.',
        ),
        keyPhrases: [
          'We both want this to succeed — here is a risk I am noticing.',
          'I see where you are coming from, and I look at one piece differently.',
          'Can we explore what happens if we combine both approaches?',
        ],
      ),
      LessonStep(
        title: 'Describe Observations, Not Labels',
        body:
            'Say what happened and its impact rather than judging motives. Calm specifics invite problem-solving instead of defensiveness.',
        takeaway: 'Facts + impact + proposal beats accusation every time.',
        keyPhrases: [
          'When deadlines shift at the last minute, the team loses review time.',
          'I noticed a gap between the plan and the prototype — how should we close it?',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'A teammate wants to skip user testing to ship two days earlier. How do you push back constructively?',
      options: [
        'That is a terrible idea and you always rush things.',
        'I get why hitting the Friday date matters. I am worried skipping testing could create costly bugs — could we run a quick 20-minute check with three users first?',
        'Whatever you want, I just will not be blamed if it breaks.',
      ],
      correctIndex: 1,
      explanation: 'It validates the goal, states the concern calmly, and offers a practical compromise.',
    ),
  ),
  Lesson(
    id: 'workplace_feedback',
    title: 'Giving Feedback People Actually Hear',
    subtitle: 'Use the Observation–Impact–Next Step structure',
    category: LessonCategory.workplace,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 6,
    summary:
        'Clear, kind feedback helps people grow faster than vague praise or delayed frustration.',
    xpReward: 60,
    steps: [
      LessonStep(
        title: 'Skip the Awkward Compliment Sandwich',
        body:
            'Burying feedback between two generic compliments makes listeners brace for the "but." Be direct, warm, and specific right away.',
        takeaway: 'Clarity is kindness — name one strength genuinely and separately.',
        comparison: PhraseComparison(
          insteadOf: 'Great job overall, you just need to be more organized in meetings, anyway keep it up!',
          trySaying: 'In today\'s standup, the updates jumped between topics, which made it hard to spot blockers. Could we try a 60-second order: done, next, blocked?',
          whyItWorks: 'It focuses on a single concrete habit and offers an easy path forward.',
        ),
        keyPhrases: [
          'In yesterday\'s meeting, I noticed...',
          'The impact for the group was...',
          'Going forward, what if we tried...?',
        ],
      ),
      LessonStep(
        title: 'Close With Collaboration',
        body:
            'Turn feedback into a two-way conversation by inviting their perspective. Sometimes they saw constraints you did not.',
        takeaway: 'Feedback works best as a dialogue, not a verdict.',
        keyPhrases: [
          'How does that land with you?',
          'Is there anything getting in the way that I should know about?',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which element makes feedback most actionable?',
      options: [
        'Waiting until the annual review to mention it.',
        'Describing a specific observable moment and a concrete next step.',
        'Keeping it broad so nobody feels singled out.',
      ],
      correctIndex: 1,
      explanation: 'Specific moments and next steps give people something concrete they can adjust right away.',
    ),
  ),
  Lesson(
    id: 'speaking_storytelling',
    title: 'Explain Complex Ideas Simply',
    subtitle: 'Hook attention with headlines, analogies, and pauses',
    category: LessonCategory.speaking,
    track: LearningTrack.speakingConfidently,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 6,
    summary:
        'Listeners lose track when you start with every backstory detail. Put your headline first, anchor it with a familiar picture, and pause to let it land.',
    xpReward: 60,
    steps: [
      LessonStep(
        title: 'Start With the Headline',
        body:
            'Open with the single sentence you want everyone to remember. Once people know where you are going, details click into place effortlessly.',
        takeaway: 'Bottom line first, supporting details second.',
        comparison: PhraseComparison(
          insteadOf: 'So last month we had a meeting, then exported three sheets, and after looking at four metrics...',
          trySaying: 'We can cut onboarding time in half by simplifying step two. Here are the three reasons why.',
          whyItWorks: 'A crisp headline immediately earns curiosity and structure.',
        ),
        keyPhrases: [
          'Here is the short version...',
          'The main takeaway is...',
          'Think of it like...',
        ],
      ),
      LessonStep(
        title: 'Use a Two-Second Pause Instead of "Um"',
        body:
            'A quiet pause feels ten times longer inside your head than to your audience. It actually signals confidence and helps listeners absorb your point.',
        takeaway: 'Silence beats filler words every single time.',
        keyPhrases: [
          'Let me pause there — any questions so far?',
          'In practice, that looks like...',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'You have 30 seconds to update executives on a project delay. What should you say first?',
      options: [
        'The complete chronological history of every email sent this week.',
        'A clear headline: what shifted, the new date, and the plan to stay protected.',
        'A long apology before mentioning the project name.',
      ],
      correctIndex: 1,
      explanation: 'Leading with the headline shows ownership and lets listeners ask for details they need.',
    ),
  ),
  Lesson(
    id: 'empathy_boundaries',
    title: 'Saying No With Kindness & Firmness',
    subtitle: 'Protect your focus without burning goodwill',
    category: LessonCategory.social,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    summary:
        'A clear, respectful "no" builds more trust than a resentful "yes." State your limit kindly without inventing long excuses.',
    xpReward: 55,
    steps: [
      LessonStep(
        title: 'Warmth + Clear Limit + Optional Alternative',
        body:
            'Skip the temptation to over-explain. Over-explaining often invites negotiation. Express appreciation, state your boundary plainly, and offer an option only if it genuinely works.',
        takeaway: 'Short, warm, and honest beats long and hesitant.',
        comparison: PhraseComparison(
          insteadOf: 'I would love to help, I just have so much going on and my cousin is visiting so maybe next week maybe not...',
          trySaying: 'Thanks for thinking of me! I am at full capacity this week, so I need to pass. I could revisit it next Wednesday if that helps.',
          whyItWorks: 'It respects both their request and your own commitments.',
        ),
        keyPhrases: [
          'I appreciate the invite, though I need to sit this one out.',
          'I cannot commit to the full scope, but I can help with...',
          'That does not fit my schedule this week — thank you for understanding.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Why should you avoid over-explaining when declining a request?',
      options: [
        'Because long excuses weaken clarity and invite people to negotiate around your reasons.',
        'Because you should never be polite when saying no.',
        'Because people prefer one-word replies.',
      ],
      correctIndex: 0,
      explanation: 'A brief, kind, direct decline is easier for the other person to accept and trust.',
    ),
  ),
  Lesson(
    id: 'speaking_concise_stories',
    title: 'Tell Memorable 60-Second Stories',
    subtitle: 'Turn everyday moments into engaging points in interviews & talks',
    category: LessonCategory.speaking,
    track: LearningTrack.speakingConfidently,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 7,
    summary:
        'Structure stories with Context, Challenge, Choice, and Change so your listener stays hooked from start to finish.',
    xpReward: 70,
    steps: [
      LessonStep(
        title: 'Follow the 4-C Arc',
        body:
            'Give one line of Context, highlight the real Challenge, explain the Choice you made, and land on the Change or lesson learned.',
        takeaway: 'Context → Challenge → Choice → Change keeps any story tight.',
        keyPhrases: [
          'The turning point came when...',
          'What I realized in that moment was...',
          'Since then, I always start by...',
        ],
      ),
      LessonStep(
        title: 'Trim the Setup, Amplify the Turning Point',
        body:
            'Spend under 15 seconds on background details. Listeners remember the moment you hesitated, adapted, or learned something surprising.',
        takeaway: 'Start as close to the action as you comfortably can.',
        comparison: PhraseComparison(
          insteadOf: 'Back in 2022 I started at a company that had four floors and a blue logo...',
          trySaying: 'Ten minutes before our biggest demo, the wifi died. We had one choice: reschedule or improvise.',
          whyItWorks: 'Immediate stakes create instant curiosity and emotional connection.',
        ),
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which part of a 60-second story deserves the most time?',
      options: [
        'Background dates and job titles.',
        'The challenge, the choice you made, and what changed.',
        'Listing every person who attended the meeting.',
      ],
      correctIndex: 1,
      explanation: 'Listeners connect most with how you navigated tension and what you learned.',
    ),
  ),
  Lesson(
    id: 'education_class_participation',
    title: 'Speaking Up in Class & Study Groups',
    subtitle: 'Ask sharp questions and build on ideas without overthinking',
    category: LessonCategory.education,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    summary:
        'Use the Anchor–Question–Connect pattern to contribute calmly during lectures, seminars, and group projects.',
    xpReward: 50,
    steps: [
      LessonStep(
        title: 'Anchor Your Question to a Specific Point',
        body:
            'Instead of worrying whether a question sounds basic, tie it directly to a slide, example, or concept from the discussion.',
        takeaway: 'Specific anchors make your question easy to follow and immediately helpful to the whole room.',
        comparison: PhraseComparison(
          insteadOf: 'Sorry, I am kind of lost on all of this...',
          trySaying: 'On the second example, could you clarify how we move from the assumption to the final result?',
          whyItWorks: 'It pinpoints the exact step and shows you were actively following along.',
        ),
        keyPhrases: [
          'Building on what was just shared...',
          'Could we walk through that step once more with a quick example?',
          'Here is how I understood it — did I capture that right?',
        ],
      ),
      LessonStep(
        title: 'Invite Quiet Voices in Group Projects',
        body:
            'Good academic teamwork means balancing speaking with listening. Pull teammates in with open prompts and clear next steps.',
        takeaway: 'A short check-in turns awkward silence into shared ownership.',
        keyPhrases: [
          'Before we lock the outline, what part do you think needs the most attention?',
          'Would you prefer tackling the research notes or the slide summary?',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which opener works best when you want clarification during a lecture?',
      options: [
        'Sorry, I probably missed something obvious.',
        'On step two of the example, could you explain why we divide by the sample size?',
        'Can you repeat the whole chapter?',
      ],
      correctIndex: 1,
      explanation: 'Naming the exact step helps the instructor answer clearly and helps classmates with the same question.',
    ),
  ),
  Lesson(
    id: 'interviews_star_stories',
    title: 'Answering Behavioral Questions Clearly',
    subtitle: 'Structure confident interview stories with STAR in under two minutes',
    category: LessonCategory.interviews,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    summary:
        'Turn past experiences into crisp, credible interview answers using Situation, Task, Action, and Result.',
    xpReward: 60,
    steps: [
      LessonStep(
        title: 'Keep Setup Brief and Focus on Your Action',
        body:
            'Interviewers want to hear what you personally decided and did. Spend 20% on Situation and Task, and 80% on Action and Result.',
        takeaway: 'Swap vague "we did" descriptions for clear "I" decisions and measurable outcomes.',
        comparison: PhraseComparison(
          insteadOf: 'We had a big project deadline and we worked really hard and it turned out fine.',
          trySaying: 'When our launch moved up by a week, I mapped the three must-have deliverables and led daily 10-minute check-ins. We shipped on time with zero critical bugs.',
          whyItWorks: 'Clear ownership and a concrete result make your answer memorable and easy to trust.',
        ),
        keyPhrases: [
          'The core challenge I needed to solve was...',
          'I chose to prioritize X first because...',
          'As a result, we improved... and I learned...',
        ],
      ),
      LessonStep(
        title: 'End With a Forward-Looking Takeaway',
        body:
            'Wrap up in one calm sentence connecting what you learned to the role you are interviewing for.',
        takeaway: 'Ending cleanly prevents rambling and leaves the interviewer with confidence.',
        keyPhrases: [
          'That experience taught me to flag risks early — something I would bring straight into this team.',
          'Happy to go deeper into any part of that if helpful.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which part of a behavioral interview answer should receive the most detail?',
      options: [
        'Long background on the company history.',
        'The specific actions you took and the result they created.',
        'Every person who was on the team.',
      ],
      correctIndex: 1,
      explanation: 'Interviewers hire based on how you think, act, and deliver outcomes under real constraints.',
    ),
  ),
  Lesson(
    id: 'speaking_drop_fillers',
    title: 'Eliminating Filler Words & Hedging',
    subtitle: 'Swap "um", "like", and "kind of" for clean pauses and direct openings',
    category: LessonCategory.speaking,
    track: LearningTrack.speakingConfidently,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    summary:
        'Build awareness of weak verbal habits and replace them with short, steady pauses that project immediate confidence.',
    xpReward: 50,
    steps: [
      LessonStep(
        title: 'Catch Soft Hedges Before Your Main Point',
        body:
            'Words like "just", "maybe", and "sort of" often slip out when we worry about sounding pushy. Removing just one hedge sharpens your message while keeping your tone warm.',
        takeaway: 'Kindness lives in your tone, not in weakening your phrasing.',
        comparison: PhraseComparison(
          insteadOf: 'I just sort of feel like maybe we could delay the review by a day?',
          trySaying: 'I recommend moving the review to Thursday so everyone can test the latest draft.',
          whyItWorks: 'Direct openings sound calm, helpful, and self-assured without feeling demanding.',
        ),
        keyPhrases: [
          'Here is what I recommend...',
          'My takeaway from this is...',
          'Let me pause for one second to phrase that cleanly.',
        ],
      ),
      LessonStep(
        title: 'Use a Clean Breath Between Ideas',
        body:
            'When you reach the end of a sentence, close your mouth, breathe once, and begin the next thought. To the listener, a one-second pause sounds thoughtful — never awkward.',
        takeaway: 'A short silent pause beats rushing into an "um" every time.',
        keyPhrases: [
          'That is a great question — here is how I see it.',
          'There are two parts to this. First...',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'What is the most effective replacement for "um" when thinking mid-sentence?',
      options: [
        'Speaking faster until the next word appears.',
        'A brief, relaxed silent pause and one steady breath.',
        'Adding "like" or "basically" to fill the gap.',
      ],
      correctIndex: 1,
      explanation: 'A calm silent pause gives your listener time to absorb your point and projects quiet confidence.',
    ),
  ),
  Lesson(
    id: 'speaking_voice_presence',
    title: 'Speaking With Calm Presence & Pacing',
    subtitle: 'Control breath, tempo, and emphasis so people want to listen',
    category: LessonCategory.speaking,
    track: LearningTrack.speakingConfidently,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    summary:
        'Use grounded pacing, key-word emphasis, and strong first sentences to sound steady in meetings, talks, and interviews.',
    xpReward: 55,
    steps: [
      LessonStep(
        title: 'Slow Your Opening Sentence by 15%',
        body:
            'Adrenaline speeds up the first ten seconds of any answer. Deliberately slowing your opening line calms your nerves and signals authority immediately.',
        takeaway: 'How you start sets the pace for the whole room.',
        comparison: PhraseComparison(
          insteadOf: 'Hi-everyone-thanks-for-joining-I-wanted-to-quickly-jump-into-this-update.',
          trySaying: 'Thanks for making time today. Here is the one update that matters most right now.',
          whyItWorks: 'Measured pacing draws listeners in and gives your main point space to land.',
        ),
      ),
      LessonStep(
        title: 'Emphasize One Key Word per Sentence',
        body:
            'Flat delivery happens when every word carries the same weight. Pick the single most important noun or verb in each sentence and lift it slightly.',
        takeaway: 'Natural contrast keeps listeners engaged without sounding theatrical.',
        keyPhrases: [
          'The key shift we made was...',
          'What matters most here is...',
          'Here is the simplest next step.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which habit most quickly calms nervous speaking at the start of a talk?',
      options: [
        'Rushing through the intro to reach the main slides.',
        'Deliberately slowing down your very first sentence after a steady breath.',
        'Memorizing every word of your talk verbatim.',
      ],
      correctIndex: 1,
      explanation: 'Slowing your first sentence lowers adrenaline and helps your natural voice settle in.',
    ),
  ),
  Lesson(
    id: 'beginner_greetings',
    title: 'Natural Greetings for Any Setting',
    subtitle: 'Open warm, confident conversations in formal and casual moments',
    category: LessonCategory.dailyLife,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 3,
    summary:
        'Pick the right greeting for friends, classmates, coworkers, and new acquaintances — and pair it with relaxed warmth.',
    xpReward: 40,
    steps: [
      LessonStep(
        title: 'Match Your Greeting to the Moment',
        body:
            'A great greeting fits the setting. Use "Good morning" or "Nice to meet you" in formal spaces, and "Hey, how is your day going?" with peers and friends.',
        takeaway: 'Simple, clear greetings always beat trying to sound overly rehearsed.',
        comparison: PhraseComparison(
          insteadOf: 'Hey... um, hi, sorry to bother you.',
          trySaying: 'Good morning! Great to see you — how is your week starting?',
          whyItWorks: 'Skipping unnecessary apologies makes your greeting sound warm, confident, and welcoming.',
        ),
        keyPhrases: [
          'Good morning! How is your day going so far?',
          'Hi, it is really nice to meet you.',
          'Hey, great to run into you again!',
        ],
      ),
      LessonStep(
        title: 'Use Names and Easy Check-Ins',
        body:
            'Adding the other person\'s name creates instant connection. Pair it with a light check-in that is easy to answer in a sentence or two.',
        takeaway: 'Greeting + Name + Warm Question sets an effortless tone.',
        keyPhrases: [
          'Hi Maya, how have you been lately?',
          'Welcome in — glad you could make it today!',
          'Take care, and have a great rest of your afternoon.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which greeting feels warmest and most confident when meeting someone new at a workshop?',
      options: [
        'Sorry, I am bad at meeting people.',
        'Hi! Nice to meet you — what brought you to this workshop?',
        'Hey.',
      ],
      correctIndex: 1,
      explanation: 'A clear greeting paired with a light, relevant question makes the other person feel instantly comfortable.',
    ),
  ),
  Lesson(
    id: 'beginner_self_intro',
    title: 'Confident Self-Introductions',
    subtitle: 'Introduce yourself clearly in 15 seconds without freezing up',
    category: LessonCategory.social,
    track: LearningTrack.speakingConfidently,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    summary:
        'Use the Name–Focus–Connection formula to introduce yourself naturally in class, at events, and in interviews.',
    xpReward: 45,
    steps: [
      LessonStep(
        title: 'Use the Name–Focus–Connection Formula',
        body:
            'Start with your name, share one short line about what you do or study, and finish with a friendly detail or open question.',
        takeaway: 'Three short sentences are all you need for a memorable introduction.',
        comparison: PhraseComparison(
          insteadOf: 'Hi, um, I am Sam, I do a bunch of stuff and yeah, nice to meet you I guess.',
          trySaying: 'Hi, I am Sam. I am studying computer science and love building helpful apps. What are you working on these days?',
          whyItWorks: 'It gives the listener two easy hooks to reply to and shows calm self-assurance.',
        ),
        keyPhrases: [
          'Hi, I am [Name] — I work on [focus] and I am excited to be here.',
          'Outside of [work/study], I really enjoy...',
          'I would love to hear what you do as well!',
        ],
      ),
      LessonStep(
        title: 'Adapt Your Intro to the Setting',
        body:
            'Keep your core sentence steady and swap just the final line: mention a shared hobby in social chats, a course goal in class, or a relevant strength in interviews.',
        takeaway: 'One flexible template beats memorizing five stiff scripts.',
        keyPhrases: [
          'In class: I am taking this course to sharpen my presentation skills.',
          'At a meetup: A friend recommended this group — have you been coming long?',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'What is the best third step after saying your name and what you do or study?',
      options: [
        'Listing your entire resume from memory.',
        'Adding one friendly detail or asking an easy question back.',
        'Apologizing for feeling nervous.',
      ],
      correctIndex: 1,
      explanation: 'A friendly detail or question turns a monologue into a two-way conversation immediately.',
    ),
  ),
  Lesson(
    id: 'beginner_asking_questions',
    title: 'Asking Questions That Keep Chats Flowing',
    subtitle: 'Move beyond dead-end yes/no prompts with genuine curiosity',
    category: LessonCategory.social,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    summary:
        'Learn how open "what" and "how" questions plus simple follow-ups take the pressure off you and make conversations effortless.',
    xpReward: 45,
    steps: [
      LessonStep(
        title: 'Swap Yes/No Prompts for "What" and "How"',
        body:
            'Questions starting with "Do you" or "Did you" often earn one-word answers. Starting with "What" or "How" invites stories, opinions, and natural warmth.',
        takeaway: 'Good questions do the heavy lifting in any conversation.',
        comparison: PhraseComparison(
          insteadOf: 'Did you have a good weekend?',
          trySaying: 'What was the highlight of your weekend?',
          whyItWorks: '"Highlight" focuses memory on one fun detail so the other person has something easy to share.',
        ),
        keyPhrases: [
          'What made you decide to try that?',
          'How did that end up going for you?',
          'What is the best part of your routine right now?',
        ],
      ),
      LessonStep(
        title: 'Build Follow-Ups From Their Last Answer',
        body:
            'You never have to invent clever topics from scratch. Pick one interesting word from what they just said and ask a brief follow-up about it.',
        takeaway: 'Curious follow-ups show you are truly listening — not just waiting to talk.',
        keyPhrases: [
          'You mentioned [detail] — how did you get into that?',
          'That sounds interesting! What surprised you most about it?',
          'Tell me more about that part.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which question is most likely to keep a friendly conversation moving?',
      options: [
        'Do you like your class?',
        'What has been the most interesting part of your class so far?',
        'Is it hard?',
      ],
      correctIndex: 1,
      explanation: 'Open "what" questions invite a real story instead of a quick yes or no.',
    ),
  ),
  Lesson(
    id: 'beginner_everyday_conversation',
    title: 'Everyday Conversation Basics',
    subtitle: 'Handle cafés, neighbors, errands, and casual chats with ease',
    category: LessonCategory.dailyLife,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    summary:
        'Build relaxed confidence for everyday interactions by balancing polite clarity, quick back-and-forth, and warm goodbyes.',
    xpReward: 45,
    steps: [
      LessonStep(
        title: 'Use Simple, Polite Clarity in Daily Moments',
        body:
            'Whether ordering coffee, asking for directions, or chatting with a neighbor, brief warmth goes a long way: smile, state what you need plainly, and add a genuine thank-you.',
        takeaway: 'Clear + kind beats stiff politeness every time.',
        comparison: PhraseComparison(
          insteadOf: 'Uh, give me one coffee. Or maybe tea. Wait, never mind.',
          trySaying: 'Hi! Could I please get a medium oat latte? Thank you so much.',
          whyItWorks: 'Calm, direct requests feel respectful and make everyday interactions smooth for both people.',
        ),
        keyPhrases: [
          'Excuse me, could you point me toward...?',
          'Thanks so much for your help — I really appreciate it.',
          'How is your neighborhood week going?',
        ],
      ),
      LessonStep(
        title: 'Balance Sharing, Listening, and a Warm Close',
        body:
            'Aim for a friendly rhythm: share one short thought, ask one simple question, listen fully, and close by wishing them well when it is time to head out.',
        takeaway: 'Short, pleasant everyday chats build confidence for bigger conversations.',
        keyPhrases: [
          'I have to run in a minute, though it was really nice catching up!',
          'Hope the rest of your day goes smoothly.',
          'See you around next time!',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which closing feels warmest when ending a quick chat with a neighbor?',
      options: [
        'Okay, bye.',
        'I should get going now — really nice talking with you! Have a great afternoon.',
        'Walk away quietly once the topic ends.',
      ],
      correctIndex: 1,
      explanation: 'Naming your transition warmly leaves a positive impression and makes future chats effortless.',
    ),
  ),
  Lesson(
    id: 'intermediate_expressing_opinions',
    title: 'Expressing Opinions Clearly & Respectfully',
    subtitle: 'Share your point of view with reasons and invite open dialogue',
    category: LessonCategory.workplace,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    summary:
        'Move past vague agreement or blunt pushback by using the View–Reason–Invitation pattern in everyday and workplace discussions.',
    xpReward: 55,
    steps: [
      LessonStep(
        title: 'Use the View–Reason–Invitation Pattern',
        body:
            'State what you think in one plain sentence, add one concrete reason behind it, and invite the other person\'s angle so the discussion stays collaborative.',
        takeaway: 'A clear opinion backed by one reason feels grounded, never aggressive.',
        comparison: PhraseComparison(
          insteadOf: 'No, that idea is never going to work.',
          trySaying: 'I lean toward keeping the scope smaller this week so we can test it with real users first. How does that tradeoff look from your side?',
          whyItWorks: 'It shares a confident point of view while showing respect for the listener\'s judgment.',
        ),
        keyPhrases: [
          'From my perspective, the main priority here is...',
          'The reason I see it that way is...',
          'I am curious where you land on that.',
        ],
      ),
      LessonStep(
        title: 'Hold Your View Without Sounding Defensive',
        body:
            'When someone disagrees, acknowledge the fair part of their reasoning before restating your key point calmly. Confidence does not require winning every exchange.',
        takeaway: 'Calm tone + specific reasoning earns far more respect than speaking louder.',
        keyPhrases: [
          'That is a fair point — the piece I am weighing differently is...',
          'I appreciate hearing another angle on this.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which response expresses an opinion most clearly and respectfully?',
      options: [
        'Whatever you guys want is fine, I do not really care.',
        'I prefer starting with the pilot group because we will learn faster with lower risk. What do you think?',
        'You are completely wrong about the timeline.',
      ],
      correctIndex: 1,
      explanation: 'Sharing a clear stance, one practical reason, and an open invitation balances assertiveness with warmth.',
    ),
  ),
  Lesson(
    id: 'intermediate_maintaining_conversations',
    title: 'Maintaining Conversations Beyond Small Talk',
    subtitle: 'Keep dialogue flowing naturally using threads and smooth bridges',
    category: LessonCategory.social,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    summary:
        'Learn to catch conversational threads inside longer answers and transition smoothly when a topic naturally wraps up.',
    xpReward: 55,
    steps: [
      LessonStep(
        title: 'Catch Conversation Threads in Their Reply',
        body:
            'Most replies hand you two or three optional threads — a feeling, a place, a decision, or a surprise. Pick the thread with the most energy and pull on it.',
        takeaway: 'Listening for the most vivid detail eliminates awkward silences.',
        comparison: PhraseComparison(
          insteadOf: 'Oh cool. Anyway, how is work?',
          trySaying: 'You mentioned moving to a new neighborhood — what surprised you most about the area so far?',
          whyItWorks: 'It proves you were listening closely and shifts the chat into richer, more personal territory.',
        ),
        keyPhrases: [
          'Going back to what you said earlier about...',
          'That reminds me of a question I have been wondering about...',
          'Wait, how did that part actually play out?',
        ],
      ),
      LessonStep(
        title: 'Bridge Naturally When a Topic Winds Down',
        body:
            'When a subject feels finished, avoid abrupt resets. Summarize briefly, share one related thought, and pivot toward a fresh angle.',
        takeaway: 'Smooth bridges keep conversations feeling unhurried and connected.',
        keyPhrases: [
          'Speaking of weekend resets, have you found any good spots nearby lately?',
          'On a slightly different note, I heard you started a new project — how is it taking shape?',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'What is the easiest way to keep a conversation going after a long answer?',
      options: [
        'Switch to an unrelated weather comment immediately.',
        'Pick one vivid detail or energy word they mentioned and ask a curious follow-up.',
        'Wait quietly for them to think of a new topic.',
      ],
      correctIndex: 1,
      explanation: 'Following the strongest thread in what someone just shared keeps the dialogue natural and engaging.',
    ),
  ),
  Lesson(
    id: 'intermediate_storytelling',
    title: 'Everyday Storytelling That Holds Attention',
    subtitle: 'Turn ordinary moments into lively, focused stories people remember',
    category: LessonCategory.speaking,
    track: LearningTrack.speakingConfidently,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    summary:
        'Shape anecdotes with a tight beginning, turning point, and landing — using one sharp detail instead of unnecessary backstory.',
    xpReward: 60,
    steps: [
      LessonStep(
        title: 'Build a Beginning, Turning Point, and Landing',
        body:
            'Open right before the moment changed, highlight the twist or decision, and wrap up with one sentence explaining why it stuck with you.',
        takeaway: 'A tight three-beat arc makes any anecdote twice as engaging.',
        comparison: PhraseComparison(
          insteadOf: 'So it was a Tuesday, I woke up at 7:10, made toast, checked my email, took the bus, and eventually we met the speaker...',
          trySaying: 'Ten minutes into the conference, the main speaker got stuck in traffic — and the organizer looked straight at me.',
          whyItWorks: 'Dropping the listener into the moment sparks immediate curiosity without rambling.',
        ),
        keyPhrases: [
          'Everything was going smoothly until...',
          'In that moment, I had to decide whether to...',
          'What stayed with me afterward was...',
        ],
      ),
      LessonStep(
        title: 'Use One Vivid Detail Instead of Five Generic Ones',
        body:
            'One specific sensory cue — a silent room, a handwritten note, a pouring rainstorm — lets the listener picture the scene effortlessly.',
        takeaway: 'Precision paints a clearer picture than exaggeration.',
        keyPhrases: [
          'The whole room went quiet for two seconds before everyone laughed.',
          'Looking back, that small surprise changed how I approach it.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which opening line hooks a listener fastest in a casual story?',
      options: [
        'Listing every step of your morning before the event started.',
        'Opening right before the unexpected turning point occurred.',
        'Explaining that the story might not actually be that interesting.',
      ],
      correctIndex: 1,
      explanation: 'Starting close to the turning point captures attention immediately and keeps your pacing crisp.',
    ),
  ),
  Lesson(
    id: 'intermediate_discussing_topics',
    title: 'Discussing Different Topics With Range',
    subtitle: 'Talk thoughtfully about culture, ideas, tech, and current events',
    category: LessonCategory.education,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    summary:
        'Move smoothly across varied subjects by zooming out to why ideas matter and staying genuinely curious even outside your comfort zone.',
    xpReward: 55,
    steps: [
      LessonStep(
        title: 'Zoom Out From Facts to Perspectives',
        body:
            'Whether discussing a book, film, study topic, or headline, facts end quickly — perspectives spark rich back-and-forth. Ask how it connects to real life.',
        takeaway: 'Moving from "what happened" to "why it matters" deepens any topic.',
        comparison: PhraseComparison(
          insteadOf: 'Yeah, that article about AI was interesting. I read it yesterday.',
          trySaying: 'What stood out to me in that article was how much it focused on human judgment. Do you think that changes what students should practice first?',
          whyItWorks: 'It turns a flat summary into a thoughtful idea exchange anyone can join.',
        ),
        keyPhrases: [
          'The part that made me pause was...',
          'I can see how this connects to...',
          'How do you think this plays out in everyday life?',
        ],
      ),
      LessonStep(
        title: 'Stay Engaged on Unfamiliar Topics',
        body:
            'You do not need to be an expert to contribute well. Be honest about what is new to you and ask a clarifying question that invites them to share their perspective.',
        takeaway: 'Genuine curiosity is more impressive than pretending to know everything.',
        keyPhrases: [
          'I have not followed that closely yet — what is the core debate around it?',
          'If I had to learn one takeaway about that topic, what would you recommend?',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'What is the strongest way to contribute when a group discusses a topic you know little about?',
      options: [
        'Stay completely silent or pretend you are already an expert.',
        'Acknowledge it is new to you and ask an open question to learn the core perspective.',
        'Change the topic back to yourself right away.',
      ],
      correctIndex: 1,
      explanation: 'Honest curiosity keeps you active in the conversation and helps others share what they care about.',
    ),
  ),
  Lesson(
    id: 'advanced_professional_communication',
    title: 'Executive-Ready Professional Communication',
    subtitle: 'Deliver crisp updates, tradeoffs, and recommendations under pressure',
    category: LessonCategory.workplace,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 6,
    summary:
        'Use Bottom Line Up Front (BLUF) framing to respect busy stakeholders, align teams quickly, and communicate difficult news with composure.',
    xpReward: 70,
    steps: [
      LessonStep(
        title: 'Lead With the Decision or Recommendation',
        body:
            'Senior audiences want the headline first, followed by two or three supporting points. Save granular history for follow-up questions.',
        takeaway: 'Start with the answer, then earn the right to share the details.',
        comparison: PhraseComparison(
          insteadOf: 'So last month we noticed three trends in the spreadsheet, then we talked to ops, and after two revisions we maybe should delay launch.',
          trySaying: 'I recommend moving launch by four days to resolve one checkout bug. Here is the customer impact and how we protect the date.',
          whyItWorks: 'Clear structure respects everyone\'s time and projects calm, reliable leadership.',
        ),
        keyPhrases: [
          'Here is the recommendation in one line:',
          'The key tradeoff we need to align on is...',
          'I am happy to walk through the underlying data if useful.',
        ],
      ),
      LessonStep(
        title: 'Own Risks Early With Proposed Next Steps',
        body:
            'Flagging issues before they become surprises builds immense trust. Pair every concern with at least one concrete option and a clear owner.',
        takeaway: 'Problems + Options + Next Step turns tension into partnership.',
        keyPhrases: [
          'I want to flag a risk early while we still have room to adjust.',
          'Here are two workable paths forward — I recommend Option B.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which opening best follows executive-ready professional communication?',
      options: [
        'Let me walk chronologically through every meeting we had this month.',
        'I recommend shifting our pilot to next Monday so we can finish QA; here are the two reasons why.',
        'I am not sure what we should do — what does everyone else think?',
      ],
      correctIndex: 1,
      explanation: 'Leading with a clear recommendation and concise rationale respects stakeholder time and drives decisions.',
    ),
  ),
  Lesson(
    id: 'advanced_presentations',
    title: 'Delivering High-Impact Presentations',
    subtitle: 'Structure persuasive talks and handle live Q&A with calm poise',
    category: LessonCategory.speaking,
    track: LearningTrack.speakingConfidently,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 7,
    summary:
        'Design presentations around one central promise, three crisp pillars, and poised answers to unexpected questions from the room.',
    xpReward: 75,
    steps: [
      LessonStep(
        title: 'Open With a Hook and Three Clear Pillars',
        body:
            'Skip reading your agenda slide word for word. Open with a sharp question, tension, or short story, then signpost three memorable ideas the audience can track easily.',
        takeaway: 'If your audience remembers one takeaway and three pillars, your presentation succeeded.',
        comparison: PhraseComparison(
          insteadOf: 'Hi everyone, today I am going to cover slides 1 through 18 about our quarterly strategy.',
          trySaying: 'Last quarter we saved teams 400 hours — yet missed one obvious bottleneck. Today I will share three shifts to fix it.',
          whyItWorks: 'Immediate stakes create curiosity and give the listener a mental map from second one.',
        ),
        keyPhrases: [
          'If you remember just one thing from today, make it this:',
          'That brings us to the second pillar:',
          'Let us pause here and look at what this means in practice.',
        ],
      ),
      LessonStep(
        title: 'Handle Live Q&A With Composure',
        body:
            'Thank the questioner, rephrase briefly so the room hears it, answer the core point in 30 seconds, and bridge back to your main takeaway if needed.',
        takeaway: 'A calm pause before answering shows mastery — never hesitation.',
        keyPhrases: [
          'That is a sharp question — let me take a second to give a direct answer.',
          'What we know today is X, and the piece we are still validating is Y.',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'How should you respond in live Q&A if you do not have the exact data on hand?',
      options: [
        'Guess confidently and hope nobody checks afterward.',
        'State clearly what you do know, admit what you will verify, and offer a specific follow-up.',
        'Skip the question without acknowledging it.',
      ],
      correctIndex: 1,
      explanation: 'Honesty paired with a concrete follow-up preserves credibility far better than improvising shaky facts.',
    ),
  ),
  Lesson(
    id: 'advanced_debates',
    title: 'Structured Debates & Persuasive Counterpoints',
    subtitle: 'Respond to opposing arguments with logic, empathy, and precision',
    category: LessonCategory.speaking,
    track: LearningTrack.conversationTechniques,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 6,
    summary:
        'Strengthen your arguments by accurately summarizing the other side, separating claims from assumptions, and rebutting calmly with evidence.',
    xpReward: 70,
    steps: [
      LessonStep(
        title: 'Steelman the Opposing View First',
        body:
            'Before disagreeing, restate the strongest version of their argument in fair language. Listeners trust your counterpoint immediately when they feel genuinely understood.',
        takeaway: 'Fair representation disarms defensiveness and sharpens your own reasoning.',
        comparison: PhraseComparison(
          insteadOf: 'That makes no sense — you clearly have not thought this through.',
          trySaying: 'If I understand you rightly, your strongest case is speed to market. Where I disagree is how that affects long-term maintenance.',
          whyItWorks: 'It narrows the debate to the exact assumption in question while keeping mutual respect high.',
        ),
        keyPhrases: [
          'The strongest version of that argument is...',
          'Where our assumptions diverge is...',
          'Even granting that point, the data still suggests...',
        ],
      ),
      LessonStep(
        title: 'Rebut With Evidence, Not Volume',
        body:
            'Anchor your response to one specific example, criterion, or consequence. Measured pace and crisp structure persuade undecided listeners faster than intensity.',
        takeaway: 'Claim + Evidence + Why It Matters beats rapid-fire talking points.',
        keyPhrases: [
          'Let us test both options against our shared goal:',
          'The concrete evidence pointing the other way is...',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Why is "steelmanning" the opposing argument effective in a debate?',
      options: [
        'It stalls for time until the timer runs out.',
        'It shows you understand their strongest point and builds trust before offering your counterpoint.',
        'It forces you to agree with every part of their view.',
      ],
      correctIndex: 1,
      explanation: 'Addressing the best version of an opposing view earns credibility and leads to sharper, fairer reasoning.',
    ),
  ),
  Lesson(
    id: 'advanced_group_discussions',
    title: 'Leading & Contributing in Group Discussions',
    subtitle: 'Guide lively multi-person conversations without dominating the room',
    category: LessonCategory.education,
    track: LearningTrack.communicationSkills,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 6,
    summary:
        'Stand out in panels, seminars, and team brainstorms by synthesizing viewpoints, pulling quieter voices in, and landing clear outcomes.',
    xpReward: 70,
    steps: [
      LessonStep(
        title: 'Synthesize Divergent Views Into Momentum',
        body:
            'When a group discussion scatters into side points, briefly group what you heard into two themes and ask which one unlocks the next step.',
        takeaway: 'People naturally look to the person who turns noise into clarity.',
        comparison: PhraseComparison(
          insteadOf: 'Stop arguing everyone, just listen to my idea instead.',
          trySaying: 'It sounds like we are weighing two real goals here — flexibility and clarity. Can we agree on which matters more first?',
          whyItWorks: 'It validates every contributor while pulling the group back toward a shared decision.',
        ),
        keyPhrases: [
          'It sounds like there are two core themes emerging...',
          'To keep us moving, could we land on one decision before diving into details?',
          'Building on both Priya and Sam\'s points...',
        ],
      ),
      LessonStep(
        title: 'Invite Quieter Voices & Balance Airtime',
        body:
            'Strong facilitators notice who has not spoken yet and create a low-pressure opening to share. Making space for others elevates the whole group\'s thinking.',
        takeaway: 'Great group leaders amplify sharp ideas — not just their own.',
        keyPhrases: [
          'We have heard a couple of angles — I would love to hear from someone who has not weighed in yet.',
          'Before we wrap, is there any risk or idea we have overlooked?',
        ],
      ),
    ],
    checkQuestion: LessonCheckQuestion(
      prompt: 'Which move adds the most value when a group discussion keeps circling without a decision?',
      options: [
        'Speaking louder until everyone adopts your preference.',
        'Briefly synthesizing the main themes and proposing one focused question to resolve the tradeoff.',
        'Checking out silently until the meeting ends.',
      ],
      correctIndex: 1,
      explanation: 'Calm synthesis aligns the room, honors contributors, and restores forward momentum.',
    ),
  ),
];
