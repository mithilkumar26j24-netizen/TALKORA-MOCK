import '../models/daily_topic.dart';
import '../models/lesson.dart';

const List<DailyConversationTopic> kDailyTopics = [
  DailyConversationTopic(
    id: 'daily_small_win',
    title: 'A Small Win Worth Sharing',
    question: 'What is one small thing that went better than expected this week?',
    context:
        'Positive, low-stakes questions make everyday conversations warmer and help people open up without feeling put on the spot.',
    category: LessonCategory.everyday,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'What made that moment stand out from your usual routine?',
      'Did you celebrate it in any small way, or notice it only afterward?',
      'How can you bring a bit more of that into next week?',
    ],
    usefulPhrases: [
      'It might sound small, but one highlight for me was...',
      'I did not expect it to go that smoothly, and it honestly made my day.',
      'What about you — any quiet wins on your end lately?',
    ],
    coachingTip:
        'Name one concrete detail instead of saying "things were fine." Specifics invite natural follow-up questions.',
  ),
  DailyConversationTopic(
    id: 'daily_curious_skill',
    title: 'Learning Something New',
    question:
        'If you had a free afternoon every week to learn any skill, what would you pick?',
    context:
        'Hypothetical curiosity prompts move small talk past weather and work updates into genuine interests and personality.',
    category: LessonCategory.everyday,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'What first sparked your curiosity about that skill?',
      'Would you rather learn it solo or with a friend?',
      'What is holding you back from trying a 20-minute starter session?',
    ],
    usefulPhrases: [
      'I have been quietly wanting to try...',
      'Even if I was terrible at it at first, it sounds genuinely fun.',
      'Do you think you would pick something practical or purely creative?',
    ],
    coachingTip:
        'Share the "why" behind your pick in one sentence, then bounce the question back with a playful choice.',
  ),
  DailyConversationTopic(
    id: 'daily_feedback_habit',
    title: 'Asking for Better Feedback',
    question:
        'What kind of feedback actually helps you grow instead of shutting you down?',
    context:
        'Talking openly about how you receive feedback lowers tension at work and shows emotional maturity.',
    category: LessonCategory.workplace,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'Can you think of a piece of feedback that stuck with you for years?',
      'Do you prefer quick reactions in the moment or time to digest them first?',
      'How do you usually ask for clearer input when advice feels vague?',
    ],
    usefulPhrases: [
      'What helps me most is hearing one specific thing to keep and one thing to adjust.',
      'I appreciate directness when it comes with context on the goal.',
      'How do you like people to share feedback with you?',
    ],
    coachingTip:
        'Use calm "I" statements to describe what works for you rather than criticizing how others give feedback.',
  ),
  DailyConversationTopic(
    id: 'daily_recharge',
    title: 'How You Truly Recharge',
    question:
        'When your energy is completely drained, what actually helps you reset?',
    context:
        'Sharing personal habits builds closeness quickly and helps friends or teammates understand what you need.',
    category: LessonCategory.listening,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'Is your recharge quiet time alone, movement, or being around certain people?',
      'What is something people assume is relaxing that actually drains you?',
      'How do you spot early signs that you need a break?',
    ],
    usefulPhrases: [
      'I used to think rest meant doing nothing, but for me it is really...',
      'It makes sense that you need a quiet reset after a week like that.',
      'What is the fastest way for you to switch off after a busy day?',
    ],
    coachingTip:
        'When the other person answers, mirror their key word ("a long walk", "no screens") before adding your own view.',
  ),
  DailyConversationTopic(
    id: 'daily_changed_mind',
    title: 'A Mind You Changed',
    question:
        'What is a small belief or habit you changed your mind about over the last year?',
    context:
        'Reflecting on changing your mind signals humility and invites thoughtful, judgment-free dialogue.',
    category: LessonCategory.empathy,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'What finally convinced you to look at it differently?',
      'Was it a person, an experience, or just trial and error?',
      'Did changing your mind feel relieving or uncomfortable at first?',
    ],
    usefulPhrases: [
      'I used to be pretty firm about..., until I tried looking at it another way.',
      'Hearing someone explain their perspective really shifted things for me.',
      'Has anything surprised you lately by turning out differently than you expected?',
    ],
    coachingTip:
        'Keep the tone reflective and curious. Showing openness encourages the other person to share honestly too.',
  ),
  DailyConversationTopic(
    id: 'daily_story_hook',
    title: 'Opening a Story Clearly',
    question:
        'What is the most memorable detour or unexpected turn you have experienced?',
    context:
        'Great storytellers hook listeners with a quick scene and a single surprising turn instead of long backstory.',
    category: LessonCategory.speaking,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'What was the exact moment you realized things were not going as planned?',
      'How did you feel while it was happening versus looking back on it now?',
      'What is the short lesson or takeaway you usually tell friends from that story?',
    ],
    usefulPhrases: [
      'The short version is, I walked in expecting one thing and left with...',
      'Looking back, that detour actually ended up being the best part.',
      'Have you ever had a plan fall apart in a weirdly good way?',
    ],
    coachingTip:
        'Aim for three beats: where you were, what surprised you, and why it mattered. Pause briefly before the punchline.',
  ),
  DailyConversationTopic(
    id: 'daily_gratitude_detail',
    title: 'Specific Appreciation',
    question:
        'Who made something easier for you recently, and what exactly did they do?',
    context:
        'Specific appreciation feels far more genuine than a casual "thanks" and strengthens everyday relationships.',
    category: LessonCategory.empathy,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'Have you had a chance to tell them how much it helped?',
      'Why did that small gesture matter more than usual?',
      'How can you pass a similar kindness along this week?',
    ],
    usefulPhrases: [
      'I really appreciated how you took a moment to...',
      'It took a lot of pressure off my week when you stepped in.',
      'Who has been in your corner lately?',
    ],
    coachingTip:
        'Pair the action with its impact: "When you [action], it helped me [impact]."',
  ),
  DailyConversationTopic(
    id: 'daily_boundary_grace',
    title: 'Protecting Your Time',
    question:
        'How do you politely decline an extra request when your plate is already full?',
    context:
        'Practicing warm, firm boundaries helps you protect your focus without sounding abrupt or defensive.',
    category: LessonCategory.workplace,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'Do you find yourself over-explaining when you say no?',
      'When is it helpful to offer an alternative timeline instead?',
      'What phrasing makes a "no" feel respectful on both sides?',
    ],
    usefulPhrases: [
      'I appreciate you thinking of me for this. I cannot take it on this week, though I could revisit it next Monday.',
      'To give my current priorities proper focus, I need to pass on this right now.',
      'How do you decide what to say yes to when things get busy?',
    ],
    coachingTip:
        'Lead with brief appreciation, state your boundary clearly, and skip unnecessary apologies.',
  ),
  DailyConversationTopic(
    id: 'daily_listening_signal',
    title: 'Being Truly Heard',
    question:
        'What does someone do that instantly makes you feel like they are really listening?',
    context:
        'Naming what good listening looks like reminds us of simple habits that create instant trust.',
    category: LessonCategory.listening,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'Do you notice it more in their questions, their pauses, or their body language?',
      'When you vent, do you usually want empathy first or quick solutions?',
      'What habit do you personally want to practice more during conversations?',
    ],
    usefulPhrases: [
      'I feel most heard when someone reflects back the heart of what I said before jumping to advice.',
      'That makes a lot of sense — taking a beat before replying changes the whole tone.',
      'When you share something tough, do you prefer a sounding board or ideas?',
    ],
    coachingTip:
        'Practice waiting one full second after someone finishes speaking before you reply.',
  ),
  DailyConversationTopic(
    id: 'daily_favorite_place',
    title: 'A Place That Feels Calm',
    question:
        'What is a local spot — a park, café, or corner — where you always feel at ease?',
    context:
        'Place-based prompts work beautifully with both new acquaintances and close friends because everyone has a favorite spot.',
    category: LessonCategory.everyday,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'What time of day do you like visiting there most?',
      'What do you usually bring or do when you go?',
      'How did you first discover it?',
    ],
    usefulPhrases: [
      'Whenever I want to slow down, I head to...',
      'It is nothing fancy, just the kind of place where you can breathe.',
      'Do you have a go-to spot like that nearby?',
    ],
    coachingTip:
        'Use one sensory detail — sound, light, or atmosphere — so the listener can picture the place.',
  ),
  DailyConversationTopic(
    id: 'daily_meeting_clarity',
    title: 'Summarizing the Point',
    question:
        'When a group discussion starts going in circles, how do you bring clarity without taking over?',
    context:
        'A calm, well-timed summary is one of the highest-impact speaking skills in any team setting.',
    category: LessonCategory.workplace,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'What words help you pause a discussion respectfully?',
      'How do you check that everyone agrees with your summary?',
      'Who do you admire for keeping meetings concise and calm?',
    ],
    usefulPhrases: [
      'Can I pause for a second to make sure we are aligned on the core decision?',
      'It sounds like we agree on the goal and just need to pick the first step.',
      'Did I capture your point fairly, or is there something I missed?',
    ],
    coachingTip:
        'Always end a summary with a check-in question so it feels collaborative rather than controlling.',
  ),
  DailyConversationTopic(
    id: 'daily_disagree_kindly',
    title: 'Disagreeing Without Friction',
    question:
        'What helps you stay calm and curious when someone sees an issue completely differently?',
    context:
        'Healthy disagreement turns potential tension into better ideas and deeper mutual respect.',
    category: LessonCategory.empathy,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'What is one question that quickly cools down a tense exchange?',
      'How do you separate the idea from the person sharing it?',
      'When is it wiser to pause a conversation and return to it later?',
    ],
    usefulPhrases: [
      'I see this a bit differently, and I would love to understand what is shaping your view.',
      'You raised a point I had not considered — here is what I am weighing too.',
      'Where do you think we actually overlap on this?',
    ],
    coachingTip:
        'Replace "Yes, but..." with "I hear that, and here is another angle I am noticing."',
  ),
  DailyConversationTopic(
    id: 'daily_explaining_simply',
    title: 'Making Complex Ideas Simple',
    question:
        'What is a topic you know well, and how would you explain it to a curious friend in 30 seconds?',
    context:
        'Trimming jargon into plain language makes you a clearer speaker in presentations, interviews, and daily life.',
    category: LessonCategory.speaking,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'Which everyday analogy helps make it click fastest?',
      'Which technical word would you leave out completely?',
      'What is the single takeaway you would want them to remember?',
    ],
    usefulPhrases: [
      'The easiest way to picture it is...',
      'At its core, it is really about solving one simple problem:',
      'Does that explanation make sense, or should I try a different example?',
    ],
    coachingTip:
        'Start with the core takeaway first, then offer one simple comparison.',
  ),
  DailyConversationTopic(
    id: 'daily_weekend_ritual',
    title: 'Favorite Weekend Ritual',
    question:
        'What small weekend ritual makes the week feel genuinely complete for you?',
    context:
        'Everyday rituals reveal what people value and spark effortless, upbeat conversations.',
    category: LessonCategory.everyday,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'How long have you been doing that ritual?',
      'Does anyone else join you, or is it strictly solo time?',
      'How does your week feel when you have to skip it?',
    ],
    usefulPhrases: [
      'My non-negotiable weekend reset is...',
      'Even if everything else is busy, keeping that hour makes a huge difference.',
      'What is one routine you look forward to every week?',
    ],
    coachingTip:
        'Ask a follow-up about how the habit started — origin stories are usually warmer than schedules.',
  ),
  DailyConversationTopic(
    id: 'daily_asking_help',
    title: 'Asking for Support Clearly',
    question:
        'Why can asking for help feel hard, and what phrasing makes it feel natural?',
    context:
        'Clear asks help others say yes confidently and prevent burnout from trying to carry everything alone.',
    category: LessonCategory.workplace,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'What makes it easy for you to say yes when someone asks for help?',
      'How do you keep an ask specific and respectful of their time?',
      'When was the last time asking early saved you real stress?',
    ],
    usefulPhrases: [
      'Could I borrow ten minutes to talk through one quick question?',
      'I would really value your eye on this before I finalize it.',
      'No rush if today is packed — what timing works best on your end?',
    ],
    coachingTip:
        'Be specific about the time needed and the exact help you want ("a quick gut check" vs. "help with everything").',
  ),
  DailyConversationTopic(
    id: 'daily_active_followup',
    title: 'Following Up Later',
    question:
        'When someone tells you about a big event coming up, how do you remember to check in afterward?',
    context:
        'Thoughtful follow-ups show people you genuinely listened and turn brief chats into lasting trust.',
    category: LessonCategory.listening,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'How does it feel when someone remembers a small detail you shared?',
      'What is an easy way to send a warm check-in message?',
      'Who is one person you could follow up with today?',
    ],
    usefulPhrases: [
      'I remembered you had that big presentation this week — how did it go?',
      'No need for a long reply, just wanted to say I was rooting for you.',
      'I am curious to hear what surprised you most about it!',
    ],
    coachingTip:
        'Keep follow-up messages light and specific — mention the exact detail they shared.',
  ),
  DailyConversationTopic(
    id: 'daily_confident_pause',
    title: 'Owning the Pause',
    question:
        'How do you usually handle awkward silences — and when does a pause actually feel comfortable?',
    context:
        'Comfort with brief silence prevents rambling and projects quiet confidence in both talks and interviews.',
    category: LessonCategory.speaking,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'Do you tend to speed up or fill gaps with "um" when nervous?',
      'What helps you slow your pace during an important answer?',
      'Who do you know who uses pauses naturally when speaking?',
    ],
    usefulPhrases: [
      'That is a great question — let me take a second to think about it.',
      'Silence feels much shorter to the listener than it does to the speaker.',
      'How do you steady yourself right before speaking up?',
    ],
    coachingTip:
        'When you need a moment to think, smile, take one breath, and start cleanly instead of rushing.',
  ),
  DailyConversationTopic(
    id: 'daily_kind_correction',
    title: 'Repairing a Misunderstanding',
    question:
        'What is the smoothest way you have cleared up a misunderstanding with a friend or teammate?',
    context:
        'Small misunderstandings happen to everyone; repairing them promptly strengthens trust more than pretending they did not happen.',
    category: LessonCategory.empathy,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'What tone helps the other person feel safe instead of defensive?',
      'Why is clarifying intent better than debating who was right?',
      'How do you check in afterward to make sure you are back on the same page?',
    ],
    usefulPhrases: [
      'I realized my wording earlier might have come across sharper than I meant — I am sorry about that.',
      'I want to make sure we are on the same page. Here is what I meant to say.',
      'Thanks for giving me the chance to clear that up together.',
    ],
    coachingTip:
        'Address the misunderstanding early, own your part plainly, and invite their perspective.',
  ),
  DailyConversationTopic(
    id: 'daily_book_or_media',
    title: 'A Story That Stuck',
    question:
        'What movie, podcast, or article gave you a phrase or idea you still think about?',
    context:
        'Talking about ideas that stuck with you creates memorable conversations with far more spark than simple recommendations.',
    category: LessonCategory.everyday,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'What was the one scene or idea that resonated most?',
      'Who would you recommend it to first?',
      'Did it change how you approached anything in real life?',
    ],
    usefulPhrases: [
      'I cannot stop thinking about one idea from...',
      'It put words to something I had felt for a while but never named.',
      'Have you watched or read anything lately that stayed with you?',
    ],
    coachingTip:
        'Skip summarizing the whole plot. Share one idea that lingered and ask if they have felt something similar.',
  ),
  DailyConversationTopic(
    id: 'daily_elevator_update',
    title: 'Giving a Crisp Update',
    question:
        'How would you share what you are currently working on in just two clear sentences?',
    context:
        'Concise updates help colleagues follow your progress effortlessly and show confidence under time pressure.',
    category: LessonCategory.workplace,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 2,
    xpReward: 25,
    followUpPrompts: [
      'What single outcome matters most for your current priority?',
      'What one detail can you leave out unless someone asks?',
      'Do you usually start with the status or the backstory?',
    ],
    usefulPhrases: [
      'Right now I am focused on..., and the next milestone is...',
      'Things are on track, with one small question I want to flag early.',
      'Happy to dive deeper if you want the details!',
    ],
    coachingTip:
        'Follow Headline -> Next Step -> Optional Question. Listeners appreciate clarity immediately.',
  ),
  DailyConversationTopic(
    id: 'daily_voice_energy',
    title: 'Speaking With Warmth',
    question:
        'What makes a speaker sound genuinely engaged instead of rehearsed or flat?',
    context:
        'Vocal variety and authentic curiosity matter just as much as word choice when you speak in front of others.',
    category: LessonCategory.speaking,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 3,
    xpReward: 25,
    followUpPrompts: [
      'How do you keep your voice relaxed when you feel nervous?',
      'Why does imagining you are speaking to one friend help so much?',
      'What cue reminds you to smile or slow down naturally?',
    ],
    usefulPhrases: [
      'When I stop trying to sound perfect and just explain it to one person, my tone softens right away.',
      'Energy comes less from being loud and more from caring about the point.',
      'What helps you feel grounded before presenting an idea?',
    ],
    coachingTip:
        'Read your response aloud once and emphasize just one key word per sentence.',
  ),
];

/// Returns one deterministic daily conversation topic for the given calendar day.
DailyConversationTopic getDailyTopicForDate(DateTime date) {
  final anchor = DateTime.utc(2026, 1, 1);
  final target = DateTime.utc(date.year, date.month, date.day);
  final dayOffset = target.difference(anchor).inDays;
  final count = kDailyTopics.length;
  final index = ((dayOffset % count) + count) % count;
  return kDailyTopics[index];
}
