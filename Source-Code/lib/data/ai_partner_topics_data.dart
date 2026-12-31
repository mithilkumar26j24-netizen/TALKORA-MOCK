import '../models/ai_partner.dart';
import '../models/lesson.dart';

const List<AiPartnerTopic> kAiPartnerTopics = [
  AiPartnerTopic(
    id: 'ai_daily_small_talk',
    title: 'Everyday Small Talk & Greetings',
    description: 'Practice warm openings, casual updates, and easy follow-ups',
    category: LessonCategory.dailyLife,
    openingLine:
        'Hey there! Nice to catch up for a minute — how has your week been going so far?',
    starterSuggestions: [
      'It has been busy in a good way! One highlight was finishing a big task. How about you?',
      'Pretty calm so far — I just started a new morning walk habit. What is new with you?',
    ],
    followUpPool: [
      'That sounds like a nice rhythm! What part of that stood out most to you?',
      'Love hearing that. Do you have any plans you are looking forward to this weekend?',
      'It is great how small routines shift a whole week. How do you usually unwind afterward?',
    ],
    sampleRewrites: [
      'My week has been really steady — one highlight was catching up with an old friend. How has your week been treating you?',
      'It has been busy in a good way, and I am looking forward to slowing down this weekend. What is one thing going well for you lately?',
    ],
  ),
  AiPartnerTopic(
    id: 'ai_education_discussion',
    title: 'Class Discussion & Teacher Check-In',
    description: 'Practice asking clear questions and sharing ideas in class',
    category: LessonCategory.education,
    openingLine:
        'Thanks for speaking up today! Which part of the topic would you like to explore or clarify first?',
    starterSuggestions: [
      'I understood the main idea, and I would love to clarify the second example. Could we walk through it?',
      'What stood out most to me was how theory connects to real projects. What example helps you remember it best?',
    ],
    followUpPool: [
      'Good anchor! How would you explain that concept in one simple sentence to a classmate?',
      'That is a thoughtful angle. What question do you think the rest of the class might still have?',
      'I appreciate how specific you are being. What feels like the clearest next step for your assignment?',
    ],
    sampleRewrites: [
      'On the second example, could you clarify how we move from the assumption to the final result? Thanks for walking through it.',
      'Here is how I understood the core idea — did I capture it fairly, or is there a detail I should double-check?',
    ],
  ),
  AiPartnerTopic(
    id: 'ai_workplace_collab',
    title: 'Workplace Updates & Collaboration',
    description: 'Practice crisp updates, calm disagreements, and clear asks',
    category: LessonCategory.workplace,
    openingLine:
        'Morning! Before we dive into tasks, give me a quick headline on where your current project stands.',
    starterSuggestions: [
      'Overall we are on track for Friday. Today I am finishing testing — one risk I want to flag early is copy review.',
      'I finished the first milestone yesterday, and I need ten minutes of feedback on slide four by 3 PM. Does that work?',
    ],
    followUpPool: [
      'Thanks for leading with the headline. If that dependency slips, what fallback option do you recommend?',
      'Super clear. How would you explain this tradeoff to someone outside our immediate team?',
      'Good call flagging it early. What is the single next step you will own after this check-in?',
    ],
    sampleRewrites: [
      'Overall we are on track for Friday\'s review. One risk to flag early is copy sign-off — I recommend booking a 10-minute check-in today to keep the launch date safe.',
      'Could you review slides 3 and 4 by 3 PM today so we stay ready for tomorrow\'s client call? Thank you for making time.',
    ],
  ),
  AiPartnerTopic(
    id: 'ai_interview_prep',
    title: 'Job Interview Practice',
    description: 'Rehearse introductions, STAR stories, and confident questions',
    category: LessonCategory.interviews,
    openingLine:
        'Welcome, and thanks for making time today! To start off, could you tell me a little about yourself and what excites you about this role?',
    starterSuggestions: [
      'Thanks for having me! I focus on building clear user experiences, and recently I led a redesign that boosted engagement. I am excited to bring that here.',
      'I am glad to be here! My background combines teamwork and analytical thinking, and this role stood out because of its real-world impact.',
    ],
    followUpPool: [
      'Strong start! Can you share a specific challenge you faced on a project and the exact action YOU took?',
      'What did that experience teach you that you would carry straight into your first 90 days here?',
      'We have a few minutes left — what thoughtful question would you like to ask me about the team or role?',
    ],
    sampleRewrites: [
      'Thanks for having me! Right now I focus on turning messy workflows into simple tools. Last year I streamlined our onboarding flow and cut drop-off by 18%, which is why your user-focused team really excited me.',
      'What would make someone genuinely successful in this role during their first 90 days?',
    ],
  ),
  AiPartnerTopic(
    id: 'ai_social_empathy',
    title: 'Social Chats & Active Listening',
    description: 'Practice empathy, warm follow-ups, and kind boundaries',
    category: LessonCategory.social,
    openingLine:
        'Honestly, I have had a lot on my plate this week and it feels good just to take a quick breather and talk.',
    starterSuggestions: [
      'That sounds really draining — thank you for sharing honestly. Do you want to vent, or brainstorm one small thing to lighten your week?',
      'I hear you! Carrying everything at once is exhausting. What part has been weighing on you the most?',
    ],
    followUpPool: [
      'Thank you for really listening — it helps not feeling rushed into advice. What helps you reset when your week gets hectic?',
      'Sometimes I feel guilty saying no to extra favors. How do you set kind boundaries without hurting relationships?',
      'I appreciate talking this through. What is one small thing you are looking forward to soon?',
    ],
    sampleRewrites: [
      'I hear you — juggling that much in one week sounds genuinely exhausting. Would it help most right now to just vent, or think of one small thing to take off your plate?',
      'I appreciate you asking. I cannot take this on this week to protect my focus, though I would love to help next Monday.',
    ],
  ),
  AiPartnerTopic(
    id: 'ai_public_speaking',
    title: 'Presenting & Handling Q&A',
    description: 'Practice crisp hooks, pitching ideas, and poised answers',
    category: LessonCategory.speaking,
    openingLine:
        'You have the stage for one minute! Give me your opening hook and the one key idea you want the audience to remember.',
    starterSuggestions: [
      'Most teams lose hours hunting for scattered notes. Today I will share three simple habits that turn chaos into clear decisions.',
      'If you remember one thing from my talk, make it this: pausing for one calm breath makes every message land stronger.',
    ],
    followUpPool: [
      'Great hook! Now imagine someone asks a tough question about your data — how would you respond calmly if you need to double-check a number?',
      'How would you explain that main idea to a non-technical listener using one simple everyday analogy?',
      'Strong presence! Give me one crisp closing sentence that leaves the room inspired to act.',
    ],
    sampleRewrites: [
      'Thanks for that sharp question. I want to give you exact figures rather than estimate — what we confirmed today is the overall 12% lift, and I will verify the breakdown and follow up right after.',
      'The simplest way to picture it is this: clear structure turns nervous energy into calm credibility.',
    ],
  ),
];

AiPartnerTopic createCustomAiTopic(
  String rawTitle, {
  LessonCategory category = LessonCategory.dailyLife,
}) {
  final cleaned = rawTitle.trim();
  final label = cleaned.isEmpty ? 'Everyday Conversation' : cleaned;
  return AiPartnerTopic(
    id: 'ai_custom_${label.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
    title: label,
    description: 'Custom conversation practice topic',
    category: category,
    openingLine:
        'Great pick — let us practice talking about "$label". How would you open this conversation or share your first thought?',
    starterSuggestions: [
      'Here is my quick take on $label: what matters most to me is keeping it clear and practical. What do you think?',
      'I have been thinking about $label lately — what is one angle you think people often overlook?',
    ],
    followUpPool: [
      'Interesting point! What is one real-life example or reason that shapes your view on $label?',
      'How would you summarize your main perspective on $label in just two clear sentences?',
      'Good pacing! If someone disagreed with you about $label, what curious question would you ask them first?',
    ],
    sampleRewrites: [
      'What interests me most about $label is how it affects everyday choices. How do you usually approach it from your side?',
      'I see two sides to $label — here is what I lean toward and why. I would love to hear your perspective too.',
    ],
  );
}
