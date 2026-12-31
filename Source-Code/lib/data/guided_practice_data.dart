import '../models/guided_practice.dart';
import '../models/lesson.dart';

const List<GuidedConversation> kGuidedConversations = [
  GuidedConversation(
    id: 'guided_first_meeting',
    title: 'Meeting Someone New',
    subtitle: 'Practice greetings, a natural intro, and an easy follow-up question',
    partnerName: 'Maya',
    setting: 'Neighborhood creative meetup',
    category: LessonCategory.dailyLife,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    xpReward: 45,
    steps: [
      GuidedPromptStep(
        id: 'gm_1',
        stageLabel: 'Step 1 · Opening',
        partnerPrompt: 'Hi there! I think we are both early — I am Maya. What brought you to tonight\'s meetup?',
        guidedHint: 'Greet her warmly using her name, give one short reason you came, and bounce a light question back.',
        sentenceStarters: [
          'Hi Maya, nice to meet you! I came because...',
          'Good to meet you, Maya! A friend recommended this because...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Warm & Friendly',
            text: 'Hi Maya, nice to meet you! I am trying to meet more curious people nearby and hear some fresh ideas. Have you been to one of these before?',
            whyItWorks: 'Uses her name, shares clear intent, and ends with an effortless yes/story question.',
          ),
          SampleResponse(
            label: 'Short & Natural',
            text: 'Nice to meet you, Maya! A coworker told me the talks here are great, so I thought I would check it out. What about you?',
            whyItWorks: 'Relaxed, approachable, and avoids over-explaining.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gm_2',
        stageLabel: 'Step 2 · Follow-Up',
        partnerPrompt: 'This is my second time — I really enjoy the mix of people. What kind of work or projects keep you busy lately?',
        guidedHint: 'Share what you do in plain language (skip jargon) and add one personal detail that invites curiosity.',
        sentenceStarters: [
          'Lately I have been focused on...',
          'I study/work in..., and the part I enjoy most is...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Engaging & Clear',
            text: 'I work on mobile design, and lately I have been learning how to write clearer user flows. Outside work, I just started baking sourdough. What do you enjoy doing outside your main project?',
            whyItWorks: 'Pairs a clear focus with a warm hobby hook and keeps the exchange two-way.',
          ),
          SampleResponse(
            label: 'Simple & Confident',
            text: 'I am studying communications right now, mostly focusing on presentation skills. It has been challenging in a good way! How did you get into your field?',
            whyItWorks: 'Honest, concise, and turns the spotlight back with an open question.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gm_3',
        stageLabel: 'Step 3 · Warm Close',
        partnerPrompt: 'Looks like the host is about to start the welcome talk!',
        guidedHint: 'Close warmly by mentioning something you enjoyed about the chat and leaving the door open.',
        sentenceStarters: [
          'It was really nice meeting you, Maya — I enjoyed hearing about...',
          'Let us catch up during the break if you have a minute...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Friendly Close',
            text: 'It was really nice meeting you, Maya! Enjoy the talk — I would love to continue chatting during the break.',
            whyItWorks: 'Positive, specific, and naturally sets up a warm reconnect.',
          ),
          SampleResponse(
            label: 'Brief & Polished',
            text: 'Thanks for the great chat, Maya. Hope you enjoy the session!',
            whyItWorks: 'Simple warmth that leaves a strong lasting impression.',
          ),
        ],
      ),
    ],
  ),
  GuidedConversation(
    id: 'guided_study_group',
    title: 'Joining a Study Group',
    subtitle: 'Contribute ideas, ask a clear question, and agree on next steps',
    partnerName: 'Arjun',
    setting: 'Library table before midterms',
    category: LessonCategory.education,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    xpReward: 45,
    steps: [
      GuidedPromptStep(
        id: 'gs_1',
        stageLabel: 'Step 1 · Joining In',
        partnerPrompt: 'Hey! Glad you joined us. We just started reviewing chapter four — which part felt trickiest for you?',
        guidedHint: 'Name one specific concept or example you want to double-check rather than saying "everything."',
        sentenceStarters: [
          'Thanks for organizing this! The part I want to clarify is...',
          'I followed the first half, and I would love to review...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Specific & Prepared',
            text: 'Thanks for organizing this! I understood the main definitions, though I got stuck on applying the formula in problem three. Could we walk through that together?',
            whyItWorks: 'Shows effort first and pinpoints exactly where the group can help.',
          ),
          SampleResponse(
            label: 'Collaborative',
            text: 'Glad to be here! I am mostly curious how everyone approached the case study question at the end of chapter four.',
            whyItWorks: 'Invites multiple viewpoints right from the start.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gs_2',
        stageLabel: 'Step 2 · Sharing an Idea',
        partnerPrompt: 'Sure! What was your first guess on how to start problem three?',
        guidedHint: 'Share your reasoning briefly, stay open to correction, and ask a check-in question.',
        sentenceStarters: [
          'My first instinct was to start by...',
          'Here is how I understood it — did I miss a step when...?',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Clear Reasoning',
            text: 'I started by listing the known variables and separating fixed costs from variable ones, though I was unsure which rate goes in the denominator. How did you set it up?',
            whyItWorks: 'Explains the thinking process clearly so teammates can pinpoint the exact gap.',
          ),
          SampleResponse(
            label: 'Open to Learning',
            text: 'I tried solving it the same way as problem one, and the numbers looked too high — so I suspect one assumption changed. Did you notice that too?',
            whyItWorks: 'Demonstrates critical thinking and invites collaborative debugging.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gs_3',
        stageLabel: 'Step 3 · Next Steps',
        partnerPrompt: 'That makes total sense now. We have twenty minutes left — how should we wrap up?',
        guidedHint: 'Propose one clear action plan so everyone leaves feeling prepared.',
        sentenceStarters: [
          'What if we spend the next ten minutes on...',
          'Before we wrap, I can share my summary notes for...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Organized Wrap-Up',
            text: 'What if we each solve one practice question solo for ten minutes, then compare answers at the end? I am happy to share my clean notes tonight too.',
            whyItWorks: 'Turns discussion into real progress and offers value to the group.',
          ),
          SampleResponse(
            label: 'Concise & Helpful',
            text: 'Let us double-check the two key formulas together, and then pick a quick check-in time tomorrow if anyone hits questions.',
            whyItWorks: 'Practical, time-aware, and keeps momentum steady.',
          ),
        ],
      ),
    ],
  ),
  GuidedConversation(
    id: 'guided_project_update',
    title: 'Giving a Clear Project Update',
    subtitle: 'Practice sharing status, flagging a risk, and proposing a path forward',
    partnerName: 'Elena',
    setting: 'Weekly team sync',
    category: LessonCategory.workplace,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    xpReward: 50,
    steps: [
      GuidedPromptStep(
        id: 'gp_1',
        stageLabel: 'Step 1 · Headline Status',
        partnerPrompt: 'How is the customer onboarding refresh tracking this week?',
        guidedHint: 'Start with the headline status first (on track / at risk), then name the next milestone.',
        sentenceStarters: [
          'Overall we are on track for..., with one detail I want to flag:',
          'Here is the quick headline: we completed..., and next up is...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Executive-Ready',
            text: 'Overall we are on track for Friday\'s internal review. Design and copy are complete, and mobile testing starts tomorrow morning. I have one small timeline question to flag early.',
            whyItWorks: 'BLUF phrasing immediately answers the question before zooming into details.',
          ),
          SampleResponse(
            label: 'Crisp & Direct',
            text: 'We finished two of the three onboarding screens ahead of schedule. The final checklist screen needs legal sign-off before we ship next Tuesday.',
            whyItWorks: 'Concrete numbers and exact dependencies keep the team aligned.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gp_2',
        stageLabel: 'Step 2 · Flagging a Risk',
        partnerPrompt: 'Good catch flagging that early. What is the risk and what do you recommend?',
        guidedHint: 'Explain the impact calmly and pair it with at least one concrete option you recommend.',
        sentenceStarters: [
          'The main risk is..., and I recommend Option A because...',
          'If sign-off slips past Thursday, here are two workable paths:',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Solutions-First',
            text: 'If legal review moves past Thursday noon, the checklist screen could slip by two days. I recommend launching the first two screens on time and enabling the checklist Friday once approved.',
            whyItWorks: 'Protects the core goal while offering a realistic fallback plan.',
          ),
          SampleResponse(
            label: 'Collaborative',
            text: 'Right now the dependency is a single paragraph review. Could we borrow 15 minutes today with legal to clear it live so we keep our full launch intact?',
            whyItWorks: 'Makes a focused, time-bound ask that resolves the bottleneck fast.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gp_3',
        stageLabel: 'Step 3 · Confirm Alignment',
        partnerPrompt: 'Splitting the rollout makes a lot of sense. Anything else you need from the team?',
        guidedHint: 'Confirm the owner, date, and thank the team briefly to close cleanly.',
        sentenceStarters: [
          'Thanks! I will follow up on... and share an update by...',
          'All set from my side — just let me know if...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Clear Ownership',
            text: 'Thanks, Elena! I will lock in the legal check-in today and post a quick status note in the channel by 4 PM tomorrow. Appreciate everyone\'s support!',
            whyItWorks: 'Leaves zero ambiguity about who does what next.',
          ),
          SampleResponse(
            label: 'Brief & Assured',
            text: 'We are all set. I will update the roadmap doc right after this call and flag anything unexpected immediately.',
            whyItWorks: 'Confident, accountable close without unnecessary rambling.',
          ),
        ],
      ),
    ],
  ),
  GuidedConversation(
    id: 'guided_interview_walkthrough',
    title: 'Interview Confidence Walkthrough',
    subtitle: 'Rehearse your intro, a strength story, and a sharp closing question',
    partnerName: 'Daniel',
    setting: 'First-round video interview',
    category: LessonCategory.interviews,
    difficulty: LessonDifficulty.intermediate,
    durationMinutes: 5,
    xpReward: 55,
    steps: [
      GuidedPromptStep(
        id: 'gi_1',
        stageLabel: 'Step 1 · Your Intro',
        partnerPrompt: 'Thanks for joining today! To kick things off, tell me a little about yourself.',
        guidedHint: 'Use Present -> Past -> Future: what you do now, one relevant achievement, and why this role excites you.',
        sentenceStarters: [
          'Thanks for having me! Right now I focus on..., and previously I...',
          'I am excited to be here. My background combines..., which is why this role stood out...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Structured & Warm',
            text: 'Thanks for having me, Daniel! Right now I build user-focused web features as a junior developer. Over the last year I helped redesign our onboarding flow, which cut drop-off by 18%. I am excited about this role because your team pairs engineering closely with real customer research.',
            whyItWorks: 'Hits Present, quantified Past result, and tailored Future motivation in 30 seconds.',
          ),
          SampleResponse(
            label: 'Authentic & Crisp',
            text: 'I am a final-year student specializing in data analytics who loves turning messy numbers into clear stories. Last summer I interned on a product team building weekly dashboards, and I am eager to bring that habit into a full-time role here.',
            whyItWorks: 'Clear value statement without reciting a résumé line by line.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gi_2',
        stageLabel: 'Step 2 · Challenge Story',
        partnerPrompt: 'Tell me about a time you navigated an unexpected challenge on a team project.',
        guidedHint: 'Keep setup brief and spend most of your time on YOUR action and the concrete result.',
        sentenceStarters: [
          'When our timeline shifted unexpectedly, I decided to...',
          'The core challenge was..., so I stepped in to...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'STAR Format',
            text: 'A week before a client demo, our main data feed broke. I organized a quick triage call, built a clean backup dataset for the core workflow, and communicated transparent status updates twice a day. We delivered the demo smoothly and fixed the root feed the next morning.',
            whyItWorks: 'Clear ownership, calm communication, and a concrete positive outcome.',
          ),
          SampleResponse(
            label: 'Reflective & Mature',
            text: 'Two teammates had conflicting visions for our project scope. I summarized both goals on one shared page and guided us to test the smallest version first. That reduced friction and helped us finish two days early.',
            whyItWorks: 'Highlights empathy, clarity, and leadership under tension.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gi_3',
        stageLabel: 'Step 3 · Your Question',
        partnerPrompt: 'We have a few minutes left — what questions do you have for me?',
        guidedHint: 'Ask a thoughtful, forward-looking question that shows genuine curiosity about success and team culture.',
        sentenceStarters: [
          'What would make someone genuinely successful in this role during...',
          'I am curious — how does the team usually...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Impact-Focused',
            text: 'What would make someone genuinely successful in this role during their first 90 days?',
            whyItWorks: 'Signals ownership and helps you learn exact expectations.',
          ),
          SampleResponse(
            label: 'Culture & Growth',
            text: 'How does the team typically share feedback and celebrate wins across projects?',
            whyItWorks: 'Shows emotional intelligence and long-term interest in collaboration.',
          ),
        ],
      ),
    ],
  ),
  GuidedConversation(
    id: 'guided_supporting_friend',
    title: 'Checking In With a Friend',
    subtitle: 'Listen with warmth, reflect back clearly, and offer supportive care',
    partnerName: 'Nadia',
    setting: 'Quiet café chat after a long week',
    category: LessonCategory.social,
    difficulty: LessonDifficulty.beginner,
    durationMinutes: 4,
    xpReward: 45,
    steps: [
      GuidedPromptStep(
        id: 'gf_1',
        stageLabel: 'Step 1 · Validate First',
        partnerPrompt: 'Honestly, I feel completely stretched thin lately — work, family, everything is hitting at once.',
        guidedHint: 'Acknowledge how heavy that sounds before offering any advice or silver linings.',
        sentenceStarters: [
          'That sounds really exhausting — thank you for telling me honestly.',
          'I hear you. Carrying all of that at the same time would drain anyone.',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Empathetic & Steady',
            text: 'That sounds genuinely overwhelming, Nadia. Thank you for being honest with me — anyone juggling all of that at once would feel drained.',
            whyItWorks: 'Creates safety by matching her emotional pace instead of minimizing it.',
          ),
          SampleResponse(
            label: 'Gentle & Curious',
            text: 'I am sorry it has all piled up at once. Which part has been weighing on you the heaviest this week?',
            whyItWorks: 'Combines care with one soft open question so she chooses where to focus.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gf_2',
        stageLabel: 'Step 2 · Support Style',
        partnerPrompt: 'I think I just feel guilty saying no to anyone, even when I am exhausted.',
        guidedHint: 'Reflect her feeling warmly and ask whether she wants a listening ear or gentle ideas.',
        sentenceStarters: [
          'It makes total sense that caring about people makes boundaries feel hard.',
          'Do you just want me to listen right now, or brainstorm one small thing to pause?',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Thoughtful Check-In',
            text: 'It makes total sense why saying no feels guilty when you care so much about showing up for everyone. Would it help most to just vent right now, or think through one small thing you could lighten this week?',
            whyItWorks: 'Reframes her guilt with kindness and respects her autonomy.',
          ),
          SampleResponse(
            label: 'Warm Reassurance',
            text: 'You give so much energy to people around you — protecting a bit of rest is completely fair. I am here to listen for as long as you need.',
            whyItWorks: 'Removes pressure and offers steady, dependable presence.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gf_3',
        stageLabel: 'Step 3 · Kind Follow-Up',
        partnerPrompt: 'Honestly, just talking it out with you made my shoulders drop a little. Thanks.',
        guidedHint: 'Reinforce that she is not alone and offer one simple, low-pressure follow-up.',
        sentenceStarters: [
          'I am really glad you shared it. Let me check in on you...',
          'Anytime! No pressure to reply long, just know I am in your corner.',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Caring Close',
            text: 'I am so glad we caught up. I will send you a quick check-in text Friday — no need for a long reply, just rooting for a calmer weekend for you!',
            whyItWorks: 'Specific, warm, and zero extra burden on a tired friend.',
          ),
          SampleResponse(
            label: 'Light & Supportive',
            text: 'Anytime, Nadia! Want to take a quick walk before heading home?',
            whyItWorks: 'Offers a gentle restorative next step without pushing.',
          ),
        ],
      ),
    ],
  ),
  GuidedConversation(
    id: 'guided_pitch_qa',
    title: 'Presenting an Idea & Handling Q&A',
    subtitle: 'Open with a hook, explain value simply, and answer tough questions calmly',
    partnerName: 'Rohan',
    setting: 'Innovation pitch review',
    category: LessonCategory.speaking,
    difficulty: LessonDifficulty.advanced,
    durationMinutes: 5,
    xpReward: 60,
    steps: [
      GuidedPromptStep(
        id: 'gq_1',
        stageLabel: 'Step 1 · Hook & Value',
        partnerPrompt: 'You have the floor — walk us through your proposal in two crisp sentences.',
        guidedHint: 'State the real problem first, then your concrete solution and expected outcome.',
        sentenceStarters: [
          'Right now teams lose..., so I propose... to achieve...',
          'Here is the one-line pitch: by..., we can...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Punchy & Clear',
            text: 'Right now new hires spend two hours hunting for basic setup guides across four tools. I propose one searchable welcome hub that cuts onboarding confusion in half during week one.',
            whyItWorks: 'Immediate problem + simple solution + tangible benefit with zero fluff.',
          ),
          SampleResponse(
            label: 'Story-Led',
            text: 'Every Monday we answer the exact same five onboarding questions manually. Building a quick interactive checklist gives our team hours back and helps newcomers feel confident on day one.',
            whyItWorks: 'Relatable pain point that sticks effortlessly in listeners\' minds.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gq_2',
        stageLabel: 'Step 2 · Tough Question',
        partnerPrompt: 'Love the idea — though why should we prioritize this over our larger roadmap goals right now?',
        guidedHint: 'Acknowledge the sharp question, stay composed, and tie your idea back to the shared priority.',
        sentenceStarters: [
          'That is a fair question — the reason I see this supporting our main goal is...',
          'I appreciate the challenge. A small two-day test lets us validate...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Composed & Strategic',
            text: 'That is a sharp question. Rather than competing with the main roadmap, a lightweight two-day pilot frees up senior engineers from repeating setup help — giving the core roadmap more focus time.',
            whyItWorks: 'Reframes the proposal as an enabler of the main priority instead of a distraction.',
          ),
          SampleResponse(
            label: 'Evidence-Focused',
            text: 'Totally fair to protect focus. I suggest testing this with just next week\'s incoming cohort and measuring saved support messages before investing any larger effort.',
            whyItWorks: 'Proposes a low-risk experiment that earns buy-in quickly.',
          ),
        ],
      ),
      GuidedPromptStep(
        id: 'gq_3',
        stageLabel: 'Step 3 · Strong Close',
        partnerPrompt: 'A two-day pilot sounds very reasonable. What is your next step?',
        guidedHint: 'End confidently with one clear milestone, owner, and timeline.',
        sentenceStarters: [
          'I will share the pilot outline by..., and we can review results on...',
          'If everyone agrees, my next step is...',
        ],
        sampleResponses: [
          SampleResponse(
            label: 'Decisive Close',
            text: 'Thank you for the feedback! I will circulate a one-page pilot plan by tomorrow noon and report back with week-one results next Friday.',
            whyItWorks: 'Locks in momentum with clear accountability and gratitude.',
          ),
          SampleResponse(
            label: 'Collaborative Close',
            text: 'Awesome — I will kick off the draft hub today and welcome one quick check-in before Monday\'s cohort starts.',
            whyItWorks: 'Confident, action-oriented, and keeps stakeholders included.',
          ),
        ],
      ),
    ],
  ),
];
