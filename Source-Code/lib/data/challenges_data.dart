import '../models/challenge.dart';
import '../models/lesson.dart';
import '../utils/formatters.dart';

const List<SpeakingChallenge> kDailyChallenges = [
  SpeakingChallenge(
    id: 'daily_ch_open_question',
    cadence: ChallengeCadence.daily,
    title: 'Ask Two Open Questions',
    prompt:
        'Start two real or practice replies today with "What" or "How" instead of a yes/no question.',
    description:
        'Open questions invite genuine stories and take pressure off you to carry the whole conversation.',
    category: LessonCategory.dailyLife,
    xpReward: 30,
    targetCount: 2,
    tips: [
      'Try "What was the highlight of your day?" instead of "Did you have a good day?"',
      'Pick one interesting word in their reply and ask a short follow-up.',
    ],
  ),
  SpeakingChallenge(
    id: 'daily_ch_drop_fillers',
    cadence: ChallengeCadence.daily,
    title: '60-Second Filler-Free Answer',
    prompt:
        'Speak aloud for one minute on any topic while replacing "um", "uh", and "like" with silent pauses.',
    description:
        'Brief pauses feel natural to listeners and instantly make your delivery sound calmer and more confident.',
    category: LessonCategory.speaking,
    xpReward: 30,
    targetCount: 1,
    tips: [
      'Take one steady breath before your very first sentence.',
      'Close your mouth for a full beat whenever you need thinking time.',
    ],
  ),
  SpeakingChallenge(
    id: 'daily_ch_warm_greeting',
    cadence: ChallengeCadence.daily,
    title: 'Greet Someone Using Their Name',
    prompt:
        'Say hello to a friend, classmate, or colleague today using their name plus one warm check-in.',
    description:
        'Using someone\'s name paired with genuine warmth creates instant rapport in everyday moments.',
    category: LessonCategory.dailyLife,
    xpReward: 25,
    targetCount: 1,
    tips: [
      'Skip apologizing for interrupting — try "Good morning, Maya! How is your week going?"',
      'Pair your greeting with a relaxed pace and eye contact.',
    ],
  ),
  SpeakingChallenge(
    id: 'daily_ch_reflect_back',
    cadence: ChallengeCadence.daily,
    title: 'Reflect Back Before Responding',
    prompt:
        'In one conversation today, summarize the other person\'s main point in your own words before giving your view.',
    description:
        'Active reflection shows you truly listened and lowers friction during busy or emotional exchanges.',
    category: LessonCategory.social,
    xpReward: 30,
    targetCount: 1,
    tips: [
      'Start with "It sounds like..." or "What I hear you saying is...".',
      'Wait one full second after they finish speaking before replying.',
    ],
  ),
  SpeakingChallenge(
    id: 'daily_ch_crisp_update',
    cadence: ChallengeCadence.daily,
    title: 'Two-Sentence Clear Update',
    prompt:
        'Deliver one project, study, or personal progress update aloud in just two crisp sentences.',
    description:
        'Leading with the headline saves everyone\'s time and projects calm, clear leadership.',
    category: LessonCategory.workplace,
    xpReward: 30,
    targetCount: 1,
    tips: [
      'Use Headline -> Next Step -> Optional Question.',
      'Leave out unnecessary backstory unless someone asks for details.',
    ],
  ),
  SpeakingChallenge(
    id: 'daily_ch_class_question',
    cadence: ChallengeCadence.daily,
    title: 'Ask One Specific Question',
    prompt:
        'Practice asking a focused question tied to a specific example, slide, or step you are learning.',
    description:
        'Anchored questions sound thoughtful, help the whole group, and remove fear of sounding unprepared.',
    category: LessonCategory.education,
    xpReward: 30,
    targetCount: 1,
    tips: [
      'Anchor your ask: "On step two of the example, could you clarify...".',
      'Paraphrase the answer briefly to lock in understanding.',
    ],
  ),
  SpeakingChallenge(
    id: 'daily_ch_star_story',
    cadence: ChallengeCadence.daily,
    title: 'Tell a 60-Second STAR Story',
    prompt:
        'Share one quick story aloud covering a brief Situation, your Action, and the concrete Result.',
    description:
        'Practicing structured stories builds effortless readiness for interviews, meetings, and talks.',
    category: LessonCategory.interviews,
    xpReward: 35,
    targetCount: 1,
    tips: [
      'Keep setup under 15 seconds and highlight what YOU decided to do.',
      'Finish with one clean takeaway sentence.',
    ],
  ),
];

const List<SpeakingChallenge> kWeeklyChallenges = [
  SpeakingChallenge(
    id: 'weekly_ch_3_days',
    cadence: ChallengeCadence.weekly,
    title: 'Speak Aloud 3 Times This Week',
    prompt:
        'Complete three short speaking sessions aloud — a daily topic, roleplay, or 1-minute self-practice.',
    description:
        'Consistency beats intensity. Three short reps a week steadily turn shy habits into natural fluency.',
    category: LessonCategory.dailyLife,
    xpReward: 80,
    targetCount: 3,
    tips: [
      'Even a 2-minute answer read aloud counts as one rep.',
      'Pair practice with an existing habit like morning coffee.',
    ],
  ),
  SpeakingChallenge(
    id: 'weekly_ch_direct_asks',
    cadence: ChallengeCadence.weekly,
    title: '3 Clear Requests or Opinions',
    prompt:
        'Practice stating three clear opinions or requests without weak hedges like "just" or "maybe."',
    description:
        'Replacing soft apologies with direct, polite phrasing builds trust and quiet authority.',
    category: LessonCategory.workplace,
    xpReward: 75,
    targetCount: 3,
    tips: [
      'Try "I recommend..." or "Could you review X by 3 PM?".',
      'Keep your tone warm — kindness lives in tone, not hesitation.',
    ],
  ),
  SpeakingChallenge(
    id: 'weekly_ch_meaningful_followups',
    cadence: ChallengeCadence.weekly,
    title: '2 Meaningful Follow-Ups',
    prompt:
        'Check in on something a friend, classmate, or teammate mentioned earlier, or practice two empathy chats.',
    description:
        'Remembering small details shows genuine care and deepens everyday relationships quickly.',
    category: LessonCategory.social,
    xpReward: 75,
    targetCount: 2,
    tips: [
      'Send a light note: "I remembered your big presentation — how did it go?"',
      'Keep it low-pressure with no expectation for a long reply.',
    ],
  ),
  SpeakingChallenge(
    id: 'weekly_ch_stories_aloud',
    cadence: ChallengeCadence.weekly,
    title: '3 Stories or Pitches Aloud',
    prompt:
        'Practice three short anecdotes, explanations, or idea pitches using a clear hook and landing.',
    description:
        'Rehearsing sharp hooks and clean endings makes you stand out in presentations, debates, and interviews.',
    category: LessonCategory.speaking,
    xpReward: 90,
    targetCount: 3,
    tips: [
      'Start close to the turning point instead of listing background dates.',
      'Slow down your first sentence by 15% and lift one key word per line.',
    ],
  ),
];

String dailyChallengePeriodKey(DateTime date) => Formatters.dateKey(date);

String weeklyChallengePeriodKey(DateTime date) {
  final monday = DateTime(date.year, date.month, date.day - (date.weekday - 1));
  return 'W-${Formatters.dateKey(monday)}';
}

SpeakingChallenge getDailyChallengeForDate(DateTime date) {
  final anchor = DateTime.utc(2026, 1, 1);
  final target = DateTime.utc(date.year, date.month, date.day);
  final dayOffset = target.difference(anchor).inDays;
  final count = kDailyChallenges.length;
  final index = ((dayOffset % count) + count) % count;
  return kDailyChallenges[index];
}
