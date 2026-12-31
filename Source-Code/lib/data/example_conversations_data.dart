import '../models/lesson.dart';

const Map<String, ExampleConversation> kExampleConversations = {
  'everyday_small_talk': ExampleConversation(
    setting: 'Neighborhood café queue, Saturday morning',
    firstSpeakerRole: 'Maya · Customer',
    secondSpeakerRole: 'Liam · Neighbor',
    lines: [
      ExampleDialogueLine(
        speaker: 'Maya',
        text: 'This cardamom pastry smells incredible. I usually grab a muffin, though I am tempted today — have you tried it?',
        explanation: 'Uses Notice–Share–Ask: names something shared in the moment, adds a quick personal note, and asks an easy question.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Liam',
        text: 'Yes, it is worth switching for! Warm right out of the oven and not too sweet. Are you heading somewhere fun this morning?',
        explanation: 'Answers clearly with one vivid detail and keeps momentum going with a light open question.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Maya',
        text: 'I am meeting a friend to sketch at the botanical garden. What about you — relaxing weekend or busy plans?',
        explanation: 'Shares a specific, interesting detail ("sketch at the botanical garden") and tosses back a friendly choice.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Liam',
        text: 'Just a quiet morning reading, actually. Enjoy sketching at the garden — hope you love the pastry!',
        explanation: 'Closes warmly with a callback to what Maya shared, leaving a genuinely positive impression.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'I usually stick to my usual, though I am tempted today — have you tried it?',
      'That sounds like such a relaxing plan. What is your favorite part about it?',
      'Enjoy the rest of your morning — it was really nice chatting!',
    ],
  ),
  'listening_reflect_back': ExampleConversation(
    setting: 'After-work walk in the park',
    firstSpeakerRole: 'Nadia · Friend',
    secondSpeakerRole: 'Arjun · Listener',
    lines: [
      ExampleDialogueLine(
        speaker: 'Nadia',
        text: 'I spent all week preparing the presentation, and my manager changed the direction an hour before the meeting.',
        explanation: 'Shares both the practical setback and the frustration underneath it.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Arjun',
        text: 'That sounds exhausting — putting in a full week of work only to pivot at the last minute would frustrate anyone.',
        explanation: 'Pauses before fixing: validates her emotion first instead of rushing to give advice.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Nadia',
        text: 'Right? I did not mind improving it, I just felt totally unseen after staying late twice.',
        explanation: 'Opens up deeper because Arjun created a safe, listening space.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Arjun',
        text: 'It sounds like feeling unheard hurt even more than the extra work. Do you just want to vent right now, or brainstorm how to bring it up?',
        explanation: 'Reflects the core word ("unheard") and checks what kind of support she actually wants.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'That sounds genuinely frustrating — no wonder you feel drained.',
      'It sounds like the hardest part was feeling unheard, not just the extra work.',
      'Do you want a sounding board right now, or ideas for next steps?',
    ],
  ),
  'workplace_clear_requests': ExampleConversation(
    setting: 'Mid-morning project check-in',
    firstSpeakerRole: 'Priya · Designer',
    secondSpeakerRole: 'Daniel · Engineer',
    lines: [
      ExampleDialogueLine(
        speaker: 'Priya',
        text: 'Quick question on Friday\'s demo — we need the updated pricing screen ready for client review tomorrow.',
        explanation: 'Leads with clear context so the listener immediately understands why this matters.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Daniel',
        text: 'Sure, what do you need from my side to keep things moving?',
        explanation: 'Responds constructively because the framing was calm and direct.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Priya',
        text: 'Could you review the two mobile layouts by 3 PM today and flag any blockers? That gives us time to polish before the demo.',
        explanation: 'Makes one specific, time-bound ask with zero guilt-tripping or over-apologizing.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Daniel',
        text: 'Yes, I can review both right after lunch and leave notes by 2:30. Thanks for flagging it early!',
        explanation: 'Confirms ownership cleanly — clear requests make saying yes effortless.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Could you review X by [time] so we are ready for [outcome]?',
      'Thanks for fitting this in — flagging any blocker early helps a ton.',
      'Does that timing work with your other priorities today?',
    ],
  ),
  'empathy_disagreements': ExampleConversation(
    setting: 'Team sprint planning meeting',
    firstSpeakerRole: 'Rohan · Project Lead',
    secondSpeakerRole: 'Sofia · Developer',
    lines: [
      ExampleDialogueLine(
        speaker: 'Rohan',
        text: 'If we compress testing into one afternoon, we can still ship the whole redesign on Friday.',
        explanation: 'States an ambitious goal driven by schedule pressure.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Sofia',
        text: 'I hear how important hitting Friday is for the launch, and I want us to succeed there too.',
        explanation: 'Finds the bridge first: validates the shared goal before disagreeing.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Sofia',
        text: 'What I noticed last release is that rushing testing caused two checkout bugs over the weekend. Could we ship the core screen Friday and follow up with polish Monday?',
        explanation: 'Uses neutral observations and proposes a constructive middle ground instead of blunt pushback.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Rohan',
        text: 'That is a fair point — protecting checkout reliability matters most. Let us scope Friday to the core flow and lock Monday for polish.',
        explanation: 'Stays collaborative because Sofia addressed the problem calmly rather than attacking the person.',
        isFirstSpeaker: true,
      ),
    ],
    usefulPhrases: [
      'I care about the same goal, and I am weighing one risk slightly differently.',
      'What I noticed last time was... — could we explore a middle option?',
      'How does that tradeoff feel from your perspective?',
    ],
  ),
  'workplace_feedback': ExampleConversation(
    setting: 'Post-meeting 1-on-1 check-in',
    firstSpeakerRole: 'Elena · Manager',
    secondSpeakerRole: 'Marcus · Analyst',
    lines: [
      ExampleDialogueLine(
        speaker: 'Elena',
        text: 'Thanks for pulling the Q3 report together. During today\'s briefing, the key takeaway did not appear until slide nine.',
        explanation: 'Skips the awkward compliment sandwich and names one concrete observation calmly.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Marcus',
        text: 'Oh, I was trying to build up the context before sharing the recommendation.',
        explanation: 'Explains his intent honestly without shutting down.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Elena',
        text: 'That makes sense. Because stakeholders only had ten minutes, they spent early energy guessing where the story was heading. What if we lead with the summary slide first next time?',
        explanation: 'Connects Observation -> Impact -> Next Step clearly while staying warm and supportive.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Marcus',
        text: 'Really helpful — leading with the headline will make my deck much sharper. I will send a quick draft outline before Thursday\'s sync.',
        explanation: 'Closes with collaboration and a clear, agreed action step.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'I noticed [specific observation], and the impact was [clear impact].',
      'Next time, I suggest trying [specific adjustment]. How does that sound to you?',
      'Thank you for being open to discussing this together.',
    ],
  ),
  'speaking_storytelling': ExampleConversation(
    setting: 'Cross-functional lunch chat',
    firstSpeakerRole: 'Tessa · Engineer',
    secondSpeakerRole: 'Ben · Marketer',
    lines: [
      ExampleDialogueLine(
        speaker: 'Ben',
        text: 'Wait, what does your team actually mean by "caching"? People say it in every meeting.',
        explanation: 'Asks openly for a plain-language explanation.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Tessa',
        text: 'In one line: caching saves frequent answers close by so we do not have to rebuild them from scratch.',
        explanation: 'Starts with the headline first so the listener gets the core idea immediately.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Tessa',
        text: 'Think of a barista keeping milk on the counter instead of walking to the back fridge for every single latte.',
        explanation: 'Uses one crisp everyday analogy that makes an abstract concept click effortlessly.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Ben',
        text: 'Oh! That actually makes complete sense — no wonder the app feels faster after the first load.',
        explanation: 'Confirms understanding immediately thanks to plain words and vivid imagery.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'The simplest way to explain it in one line is...',
      'Think of it like [everyday analogy].',
      'Does that picture click, or should I try a different example?',
    ],
  ),
  'empathy_boundaries': ExampleConversation(
    setting: 'Late Tuesday Slack check-in',
    firstSpeakerRole: 'Owen · Peer',
    secondSpeakerRole: 'Hannah · Coordinator',
    lines: [
      ExampleDialogueLine(
        speaker: 'Owen',
        text: 'Hey, could you take over formatting our 20-page handbook before tomorrow morning?',
        explanation: 'Makes an urgent last-minute request.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Hannah',
        text: 'I appreciate you thinking of me for this — I know it is important to get the handbook polished.',
        explanation: 'Opens with genuine warmth before stating her boundary.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Hannah',
        text: 'I cannot take it on tonight because I am finishing the client deck, though I can review the final layout Thursday afternoon or share our template now.',
        explanation: 'Gives one firm limit plus two helpful alternatives without vague "maybes" or guilty excuses.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Owen',
        text: 'Completely fair! The template would help a ton tonight, and we can polish the layout together Thursday.',
        explanation: 'Accepts the boundary warmly because Hannah was clear, respectful, and solution-oriented.',
        isFirstSpeaker: true,
      ),
    ],
    usefulPhrases: [
      'I appreciate you asking. I cannot take this on right now to keep my current commitments solid.',
      'What I can offer is [specific alternative] on [day].',
      'Thanks for understanding — glad we found a workable plan.',
    ],
  ),
  'speaking_concise_stories': ExampleConversation(
    setting: 'Product interview panel',
    firstSpeakerRole: 'Jordan · Interviewer',
    secondSpeakerRole: 'Kavya · Candidate',
    lines: [
      ExampleDialogueLine(
        speaker: 'Jordan',
        text: 'Tell me about a time a presentation did not go as planned.',
        explanation: 'Invites a short story demonstrating resilience and judgment.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Kavya',
        text: 'Ten minutes before a client demo, our live Wi-Fi cut out completely and none of our slides would load.',
        explanation: 'Follows the 4-C Arc: opens right at Context and Challenge without wasting time on backstory.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Kavya',
        text: 'Instead of postponing, I drew the three core steps on a whiteboard and turned the demo into an interactive Q&A.',
        explanation: 'Highlights the concrete Choice she made under real pressure.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Kavya',
        text: 'The client ended up signing that week, and since then I always prepare a one-page offline backup.',
        explanation: 'Lands cleanly on the Change and takeaway in under 60 seconds.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Ten minutes before [event], we ran into an unexpected challenge:',
      'In that moment, I chose to [action] instead of waiting.',
      'Since then, I always [concrete lesson learned].',
    ],
  ),
  'education_class_participation': ExampleConversation(
    setting: 'University seminar discussion',
    firstSpeakerRole: 'Dr. Nair · Instructor',
    secondSpeakerRole: 'Aisha · Student',
    lines: [
      ExampleDialogueLine(
        speaker: 'Dr. Nair',
        text: 'That wraps up the regression model walkthrough. Thoughts on applying it to our survey dataset?',
        explanation: 'Opens the floor for student questions and discussion.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Aisha',
        text: 'On the second step of the example, could you clarify why we excluded the missing weekend entries instead of averaging them?',
        explanation: 'Anchors her question to one exact step instead of saying "I am lost."',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Dr. Nair',
        text: 'Great catch! Weekend traffic behaved completely differently, so averaging would distort weekday predictions.',
        explanation: 'Gives a clear, helpful explanation that benefits the entire class.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Aisha',
        text: 'Got it — so we should check whether missing values follow a pattern before filling them in. Thanks, that really helps for the lab!',
        explanation: 'Paraphrases the key takeaway to lock it in and thank the instructor confidently.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'On step two of the example, could you clarify why...?',
      'Here is how I understood that takeaway — did I capture it right?',
      'Building on that point, how would this work in a smaller group?',
    ],
  ),
  'interviews_star_stories': ExampleConversation(
    setting: 'Final-round video interview',
    firstSpeakerRole: 'Claire · Hiring Manager',
    secondSpeakerRole: 'Dev · Candidate',
    lines: [
      ExampleDialogueLine(
        speaker: 'Claire',
        text: 'Can you share a time you helped a team hit a tight deadline?',
        explanation: 'Classic behavioral prompt best answered with STAR structure.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Dev',
        text: 'Last quarter a partner moved our launch up by five days, and we still had twelve open tasks across three teams.',
        explanation: 'Situation & Task kept tight in just one focused sentence.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Dev',
        text: 'I sorted the list into must-haves versus follow-ups and ran a focused 10-minute standup every morning to clear blockers early.',
        explanation: 'Clear "I" ownership showing decision-making and execution.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Dev',
        text: 'We launched on the new date with zero critical bugs — and flagging scope early is a habit I would bring straight to this team.',
        explanation: 'Ends with a concrete Result plus a forward-looking bridge to the role.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'The core challenge I needed to solve was...',
      'I chose to prioritize X first so we could...',
      'As a result, we delivered [outcome], and it taught me to...',
    ],
  ),
  'speaking_drop_fillers': ExampleConversation(
    setting: 'Weekly product review meeting',
    firstSpeakerRole: 'Mei · Lead',
    secondSpeakerRole: 'Lucas · Analyst',
    lines: [
      ExampleDialogueLine(
        speaker: 'Mei',
        text: 'Lucas, should we expand the free trial from seven days to fourteen?',
        explanation: 'Asks for a direct recommendation in front of the team.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Lucas',
        text: 'Good question — let me take a second to check the numbers.',
        explanation: 'Replaces "um, uh, well..." with a composed breath and clear pause.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Lucas',
        text: 'I recommend keeping seven days for now. Most active users decide by day four, so extending delays clear feedback without lifting conversions.',
        explanation: 'Drops weak hedges ("sort of", "maybe") and leads cleanly with "I recommend."',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Mei',
        text: 'Super clear reasoning. Let us keep seven days and revisit next quarter.',
        explanation: 'Direct phrasing builds immediate confidence and speeds up team alignment.',
        isFirstSpeaker: true,
      ),
    ],
    usefulPhrases: [
      'I recommend testing [option] because [concise reason].',
      'Let me pause for one second to give you a direct answer.',
      'My main takeaway from the data is...',
    ],
  ),
  'speaking_voice_presence': ExampleConversation(
    setting: 'Opening of a project kickoff',
    firstSpeakerRole: 'Nina · Presenter',
    secondSpeakerRole: 'Omar · Stakeholder',
    lines: [
      ExampleDialogueLine(
        speaker: 'Nina',
        text: 'Thanks for making time today. Here is the one goal that matters most for this launch.',
        explanation: 'Slows the opening line by 15% and emphasizes "one goal" to steady the room.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Omar',
        text: 'Appreciate jumping right to it — what is our biggest milestone first?',
        explanation: 'Engages immediately because Nina\'s calm pace captured attention.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Nina',
        text: 'First, getting customer feedback from twenty teams by May 15. Everything else builds cleanly on what we learn there.',
        explanation: 'Uses natural pauses and lifts key words ("twenty teams", "May 15") so the priority sticks.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Omar',
        text: 'Crystal clear. Count me in to help line up those first interviews.',
        explanation: 'Grounded pacing communicates reliability and inspires immediate buy-in.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Thanks for making time today. Here is the one thing that matters most.',
      'Let us focus on the key shift first...',
      'Here is the simplest next step to move forward.',
    ],
  ),
  'beginner_greetings': ExampleConversation(
    setting: 'First morning at a community workshop',
    firstSpeakerRole: 'Zoe · Attendee',
    secondSpeakerRole: 'Ravi · Attendee',
    lines: [
      ExampleDialogueLine(
        speaker: 'Zoe',
        text: 'Good morning! It is really nice to meet you — I am Zoe.',
        explanation: 'Uses a clear, warm greeting matched to meeting someone new.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Ravi',
        text: 'Good morning, Zoe! Nice to meet you too — I am Ravi. How is your morning going so far?',
        explanation: 'Uses her name right away to build warmth and adds an easy check-in.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Zoe',
        text: 'Going great so far, just grabbing coffee before we start. What brought you to this workshop?',
        explanation: 'Pairs a relaxed update with a light, relevant question.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Ravi',
        text: 'A friend recommended it for public speaking practice. Looks like we are starting — enjoy the session, Zoe!',
        explanation: 'Ends with a warm, friendly transition instead of stopping awkwardly.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Good morning! How is your day going so far?',
      'Hi [Name], it is really nice to meet you!',
      'Enjoy the session — great chatting with you.',
    ],
  ),
  'beginner_self_intro': ExampleConversation(
    setting: 'First day in a new study group',
    firstSpeakerRole: 'Grace · Student',
    secondSpeakerRole: 'Tariq · Student',
    lines: [
      ExampleDialogueLine(
        speaker: 'Grace',
        text: 'Hi! I am Grace. I am studying biology and hoping to get better at explaining research clearly.',
        explanation: 'Applies Name–Focus–Connection cleanly in just two relaxed sentences.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Tariq',
        text: 'Nice to meet you, Grace! I am Tariq — I am in the same course and love working on lab projects.',
        explanation: 'Mirrors the warm structure and shares one approachable detail.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Grace',
        text: 'Awesome! Which chapter are you focusing on first for the midterm?',
        explanation: 'Follows her intro with a simple question so the chat becomes two-way.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Tariq',
        text: 'Cell signaling — definitely the trickiest part for me. Happy to compare notes later!',
        explanation: 'Creates instant rapport and an easy next step.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Hi, I am [Name]. I am studying/working on [focus] and really enjoy [detail].',
      'What brought you into this group or project?',
      'Really glad to meet you — looking forward to working together!',
    ],
  ),
  'beginner_asking_questions': ExampleConversation(
    setting: 'Monday morning hallway chat',
    firstSpeakerRole: 'Noah · Coworker',
    secondSpeakerRole: 'Mina · Coworker',
    lines: [
      ExampleDialogueLine(
        speaker: 'Noah',
        text: 'Hey Mina! What was the highlight of your weekend?',
        explanation: 'Uses an open "What" question instead of a flat yes/no "Did you have a good weekend?"',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Mina',
        text: 'Honestly, trying a little pottery class on Saturday — I made a slightly crooked mug!',
        explanation: 'The open prompt immediately unlocks a vivid, cheerful story.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Noah',
        text: 'A pottery class sounds fun! What made you decide to try it?',
        explanation: 'Hooks directly onto her last answer ("pottery class") with a curious follow-up.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Mina',
        text: 'I wanted a screen-free hobby, and it was weirdly relaxing. Do you have any fun plans coming up?',
        explanation: 'Answers warmly and invites Noah to share in return.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'What was the highlight of your weekend?',
      'You mentioned [detail] — what made you decide to try it?',
      'How did that end up going for you?',
    ],
  ),
  'beginner_everyday_conversation': ExampleConversation(
    setting: 'Outside the apartment lobby',
    firstSpeakerRole: 'Leo · Resident',
    secondSpeakerRole: 'Anika · Neighbor',
    lines: [
      ExampleDialogueLine(
        speaker: 'Leo',
        text: 'Hi Anika! Sorry to cut through — could I hold the elevator for you?',
        explanation: 'Polite, helpful everyday phrasing that feels effortless.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Anika',
        text: 'Thank you so much, my hands are completely full with groceries!',
        explanation: 'Offers clear appreciation and opens a natural friendly moment.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Leo',
        text: 'No problem at all. How is your week treating you so far?',
        explanation: 'Adds one relaxed, low-pressure check-in.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Anika',
        text: 'Pretty smooth, just ready for dinner. Thanks again for the help — have a great evening!',
        explanation: 'Warm, concise goodbye that keeps neighbor rapport friendly.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Thanks so much — I really appreciate the help!',
      'How is your week going so far?',
      'Nice running into you — have a great evening!',
    ],
  ),
  'intermediate_expressing_opinions': ExampleConversation(
    setting: 'Design team planning discussion',
    firstSpeakerRole: 'Sonia · Product Manager',
    secondSpeakerRole: 'Ethan · Engineer',
    lines: [
      ExampleDialogueLine(
        speaker: 'Sonia',
        text: 'Should we include custom themes in our very first release?',
        explanation: 'Opens a tradeoff discussion needing clear viewpoints.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Ethan',
        text: 'I lean toward waiting until release two so we can focus on speed and reliability first. How does that tradeoff look from your side?',
        explanation: 'Follows View -> Reason -> Invitation calmly without shutting down the idea.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Sonia',
        text: 'That is a fair point — reliability definitely comes first. The one piece I am weighing is whether dark mode alone satisfies early users.',
        explanation: 'Acknowledges his point first before offering her nuanced angle.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Ethan',
        text: 'Dark mode by itself is super doable and gives users real value without delaying launch. Let us scope that in.',
        explanation: 'Shows how respectful opinions lead cleanly to better compromises.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'I lean toward [option] because [reason]. How does that look from your side?',
      'That is a fair point — the piece I am weighing differently is...',
      'I appreciate hearing your angle on this.',
    ],
  ),
  'intermediate_maintaining_conversations': ExampleConversation(
    setting: 'Coffee break at a conference',
    firstSpeakerRole: 'Kiran · Attendee',
    secondSpeakerRole: 'Chloe · Attendee',
    lines: [
      ExampleDialogueLine(
        speaker: 'Kiran',
        text: 'That last talk got me thinking — I just moved to a smaller team this year, and communication changed overnight.',
        explanation: 'Drops two rich conversation threads ("smaller team" and "communication changed").',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Chloe',
        text: 'You mentioned moving to a smaller team — what surprised you most about the shift?',
        explanation: 'Catches the most energetic thread instead of giving a flat reaction.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Kiran',
        text: 'We spend way less time in status meetings and way more time just sketching ideas together on a whiteboard.',
        explanation: 'Rewards the thoughtful follow-up with genuine insight.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Chloe',
        text: 'Speaking of quick collaboration, have you found any good tools for sharing those sketches afterward?',
        explanation: 'Uses a smooth bridge ("Speaking of...") to naturally guide the chat forward.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'You mentioned [thread] — what surprised you most about that?',
      'Speaking of [related topic], have you ever tried...?',
      'Going back to what you said earlier, how did that turn out?',
    ],
  ),
  'intermediate_storytelling': ExampleConversation(
    setting: 'Friends catching up over dinner',
    firstSpeakerRole: 'Maya · Storyteller',
    secondSpeakerRole: 'Victor · Friend',
    lines: [
      ExampleDialogueLine(
        speaker: 'Victor',
        text: 'How did your solo train trip go last weekend?',
        explanation: 'Sets up an invitation for a short, engaging anecdote.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Maya',
        text: 'Five minutes after boarding, the conductor announced our train was taking a surprise detour along the coast.',
        explanation: 'Drops straight into the turning point instead of rambling through morning errands.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Maya',
        text: 'The whole carriage went quiet — then everyone pressed against the windows watching the sunset over the cliffs.',
        explanation: 'Uses one vivid sensory detail so Victor can picture the exact moment.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Victor',
        text: 'No way, that sounds unforgettable! Best possible delay.',
        explanation: 'The tight beginning-turning point-landing arc keeps listeners engaged end to end.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Everything was going as planned until...',
      'The whole room went quiet for a second, and then...',
      'Looking back, that surprise detour ended up being the best part.',
    ],
  ),
  'intermediate_discussing_topics': ExampleConversation(
    setting: 'Campus book club meetup',
    firstSpeakerRole: 'Leila · Member',
    secondSpeakerRole: 'Jonah · Member',
    lines: [
      ExampleDialogueLine(
        speaker: 'Leila',
        text: 'I have not followed urban design closely before, so this chapter felt completely new to me.',
        explanation: 'Stays honest about an unfamiliar topic instead of pretending to know everything.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Jonah',
        text: 'Me too at first! What stood out most was how tiny sidewalk benches change whether neighbors actually talk.',
        explanation: 'Zooms out from dry facts to a relatable human perspective.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Leila',
        text: 'That really makes sense — it connects to why our favorite campus plaza always feels so lively. Do you think remote work changes how we need those spaces?',
        explanation: 'Connects the topic to real life and invites a deeper layer of discussion.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Jonah',
        text: 'Definitely! People crave casual public places even more when they work from home.',
        explanation: 'Shows how curiosity keeps any multi-topic conversation flowing smoothly.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'That topic is pretty new to me — what is the core takeaway you noticed?',
      'What stood out most was how this connects to everyday life.',
      'How do you think this plays out over the next few years?',
    ],
  ),
  'advanced_professional_communication': ExampleConversation(
    setting: 'Executive steering review',
    firstSpeakerRole: 'Isha · Program Lead',
    secondSpeakerRole: 'Martin · VP',
    lines: [
      ExampleDialogueLine(
        speaker: 'Isha',
        text: 'I recommend moving the regional rollout by four days so we can resolve one payment retry bug. Here are the two tradeoffs.',
        explanation: 'Uses BLUF (Bottom Line Up Front) — states the recommendation clearly in the very first sentence.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Martin',
        text: 'Thanks for leading with the recommendation. What happens if we launch on time instead?',
        explanation: 'Focuses immediately on decision criteria because Isha framed the issue tightly.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Isha',
        text: 'Roughly 2% of retries could fail silently on day one. Holding four days protects customer trust and still keeps our monthly revenue target intact.',
        explanation: 'Pairs the risk with crisp quantified impact and protects stakeholder priorities.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Martin',
        text: 'Clear call — let us take the four days and confirm the green light Friday morning.',
        explanation: 'Decisive ownership + clear options turn tough updates into strong leadership moments.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'I recommend [action] because [concise rationale]. Here is the tradeoff:',
      'I want to flag this risk early while we still have clear options.',
      'Here are two paths forward — I recommend Option B.',
    ],
  ),
  'advanced_presentations': ExampleConversation(
    setting: 'Post-talk Q&A at a team summit',
    firstSpeakerRole: 'David · Presenter',
    secondSpeakerRole: 'Keiko · Audience Member',
    lines: [
      ExampleDialogueLine(
        speaker: 'Keiko',
        text: 'Your three onboarding pillars look strong — do you already have retention numbers for enterprise accounts?',
        explanation: 'Asks a sharp live Q&A question that tests preparation.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'David',
        text: 'Great question — to repeat for everyone, Keiko is asking about enterprise retention trends under the new onboarding.',
        explanation: 'Thanks the questioner and rephrases cleanly so the whole room follows.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'David',
        text: 'We saw a 12% lift in week-two activation across all cohorts. I want to verify the exact enterprise breakdown rather than estimate, and I will post it in the deck notes today.',
        explanation: 'Shares verified data honestly, avoids guessing, and commits to one clear follow-up.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Keiko',
        text: 'Appreciate the straight answer — looking forward to seeing that breakdown.',
        explanation: 'Honesty and calm poise strengthen audience trust immediately.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'Great question — to repeat for the room, you are asking about...',
      'Here is what we know today, and I will verify the exact slice rather than guess.',
      'If you remember one takeaway from today, let it be this:',
    ],
  ),
  'advanced_debates': ExampleConversation(
    setting: 'Moderated policy debate practice',
    firstSpeakerRole: 'Alex · Speaker A',
    secondSpeakerRole: 'Sana · Speaker B',
    lines: [
      ExampleDialogueLine(
        speaker: 'Alex',
        text: 'Making attendance optional encourages independence and lets students manage their own study pace.',
        explanation: 'Presents a clear, reasoned opening position.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Sana',
        text: 'The strongest version of Alex\'s case is that self-directed learners thrive with autonomy — and I agree flexibility matters.',
        explanation: 'Steelmans the opposing argument fairly before introducing her counterpoint.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Sana',
        text: 'Where our assumptions diverge is on collaborative courses. When half the room skips discussions, even present students lose peer learning.',
        explanation: 'Rebuts cleanly by isolating the specific assumption and impact instead of attacking the speaker.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Alex',
        text: 'Fair distinction — perhaps lectures can stay flexible while seminar discussions keep light participation guidelines.',
        explanation: 'Respectful precision moves debates from ego clashes toward sharper thinking.',
        isFirstSpeaker: true,
      ),
    ],
    usefulPhrases: [
      'The strongest version of that argument is...',
      'Where our assumptions diverge is...',
      'Testing both views against our shared goal shows...',
    ],
  ),
  'advanced_group_discussions': ExampleConversation(
    setting: 'Cross-team strategy workshop',
    firstSpeakerRole: 'Farah · Facilitator',
    secondSpeakerRole: 'Noah · Contributor',
    lines: [
      ExampleDialogueLine(
        speaker: 'Farah',
        text: 'It sounds like two themes are emerging here: simplifying onboarding for new users, and adding power tools for veterans.',
        explanation: 'Synthesizes a lively multi-person exchange into two clear themes.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Noah',
        text: 'Yes, we have been going back and forth because both matter a lot.',
        explanation: 'Feels heard because the facilitator captured the real tension accurately.',
        isFirstSpeaker: false,
      ),
      ExampleDialogueLine(
        speaker: 'Farah',
        text: 'We have heard several voices from product — before we decide, I would love to hear from support on which issue causes more confusion today.',
        explanation: 'Actively balances airtime by inviting quieter perspectives with a focused prompt.',
        isFirstSpeaker: true,
      ),
      ExampleDialogueLine(
        speaker: 'Noah',
        text: 'Good call — their insight will help us pick the right order fast.',
        explanation: 'Aligns the group cleanly around informed decision-making.',
        isFirstSpeaker: false,
      ),
    ],
    usefulPhrases: [
      'It sounds like two core themes are emerging...',
      'Before we decide, I would love to hear from someone who has not weighed in yet.',
      'Can we agree on which priority unlocks the biggest impact first?',
    ],
  ),
};

ExampleConversation? exampleConversationForLesson(String lessonId) =>
    kExampleConversations[lessonId];
