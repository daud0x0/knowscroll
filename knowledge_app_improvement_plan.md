# Knowledge Scroll App --- Improvement & Feature Expansion Plan

Version: 1.1

This document outlines **design improvements, UX changes, and new
features** for the current version of the micro‑learning scrolling
application.

The goal is to evolve the product from a **static fact viewer** into a
**highly engaging micro‑learning platform** similar to the engagement
mechanics used by TikTok, Duolingo, and trivia apps.

------------------------------------------------------------------------

# 1. Core UX Problems in Current Version

## 1.1 Card Feels Static

Current cards appear like a **static slide or poster** rather than an
interactive object.

Impact: - Low engagement - Users read and immediately swipe away - No
dopamine loop

Required Fix: - Add micro‑interactions - Reveal additional content after
tap

Example Flow:

User sees fact\
↓\
User taps card\
↓\
Explanation slides up\
↓\
User swipes to next

------------------------------------------------------------------------

## 1.2 Text Density Too High

The current card text uses long sentence formatting.

Example:

Someone paid \$14,000 for the bra worn by Marilyn Monroe in the film
"Some Like It Hot".

Problem: Mobile reading works better with **short vertical lines**.

Recommended Format:

FACT

Someone paid \$14,000\
for Marilyn Monroe's bra\
from the movie\
"Some Like It Hot"

------------------------------------------------------------------------

## 1.3 Weak Call‑To‑Action

Button label:

"Interesting truth!"

Problem: This does not clearly indicate what the user action does.

Recommended replacements:

Reveal More\
Learn Why\
Show Explanation\
Tap for context

------------------------------------------------------------------------

# 2. UI Improvements

## 2.1 Navigation Bar

Problem: Bottom navigation visually competes with the content.

Solution: Reduce prominence.

Recommended:

Active icon: white\
Inactive icons: grey\
Background: darker shade

------------------------------------------------------------------------

## 2.2 Content Priority

Content should dominate the screen.

Recommended layout:

Top section: - XP - Level - Streak

Center: - Fact / Quiz / Word

Bottom: - Interaction actions

------------------------------------------------------------------------

## 2.3 Swipe Indicator

Current swipe hint is too subtle.

Recommended:

Animated arrow indicator

Example text:

Swipe ↑ for next fact

------------------------------------------------------------------------

## 2.4 Card Motion

Cards should animate slightly when loaded.

Recommended animations:

Fade in + slight upward motion

Flutter implementation ideas:

AnimatedOpacity\
AnimatedSlide

------------------------------------------------------------------------

# 3. New Card Types

Currently the app only uses **Fact cards**.

To prevent boredom, rotate content types.

------------------------------------------------------------------------

## 3.1 Quiz Card

Structure:

Question\
Options (3--4)\
Correct answer\
Explanation

Example:

QUIZ

Which animal has three hearts?

A Octopus\
B Dolphin\
C Whale

User taps answer.

Then explanation appears.

------------------------------------------------------------------------

## 3.2 True / False Card

Example:

TRUE OR FALSE

Bananas are radioactive.

User taps answer.

Explanation appears.

------------------------------------------------------------------------

## 3.3 Word Card

Example:

WORD

Serendipity

Guess the meaning.

Tap to reveal.

Meaning: Finding something valuable by accident.

------------------------------------------------------------------------

## 3.4 Philosophy Card

Example:

PHILOSOPHY

"The unexamined life is not worth living."

--- Socrates

Tap to reveal explanation.

------------------------------------------------------------------------

# 4. Feed Algorithm (MVP)

Start with a simple distribution.

Example order:

fact\
quiz\
word\
fact\
true/false\
quiz\
fact

Goal: Avoid repetition.

------------------------------------------------------------------------

# 5. Interaction Features

## 5.1 Reaction System

Allow quick reactions.

Examples:

Mind Blown\
Cool\
Interesting

Purpose: - increases engagement - gives lightweight feedback

------------------------------------------------------------------------

## 5.2 Save Feature (Improved)

Current save icon is in header.

Better placement:

Right side of card

Similar to TikTok style interaction stack.

Recommended actions:

Like\
Save\
Share

------------------------------------------------------------------------

# 6. Gamification Improvements

## 6.1 XP Rewards

Examples:

View card → +1 XP

Correct quiz → +5 XP

Daily challenge → +20 XP

------------------------------------------------------------------------

## 6.2 Streak System

Display streak on home screen.

Example:

🔥 3 Day Streak

Reward ideas:

XP bonus\
Achievement badges

------------------------------------------------------------------------

## 6.3 Level Progress Bar

Show level progress visually.

Example:

Level 2\
156 / 300 XP

Progress bar improves motivation.

------------------------------------------------------------------------

# 7. Daily Challenge Mode

Feature idea:

5 questions\
30 seconds

User gets a final score.

Example:

Score: 4 / 5

Leaderboard can be added later.

Purpose: Increase daily retention.

------------------------------------------------------------------------

# 8. Content Strategy

The biggest requirement for the product is **large content volume**.

Minimum recommendation for launch:

1000+ cards

Distribution:

Facts: 400\
Quizzes: 300\
Words: 200\
True/False: 100

------------------------------------------------------------------------

# 9. Flutter Implementation Notes

Recommended widgets:

PageView.builder (vertical)

Each page = card widget.

Benefits:

Smooth scrolling\
TikTok style experience\
Easy infinite feed

------------------------------------------------------------------------

## 9.1 Performance

Prefetch next cards.

Example:

While user views card 1\
Load card 2--5 in background

Prevents loading delays.

------------------------------------------------------------------------

# 10. Database Structure

Recommended flexible schema.

Table: cards

Fields:

id\
type\
category\
title\
content\
options\
correct_answer\
explanation\
difficulty\
created_at

------------------------------------------------------------------------

# 11. Future Growth Features

These are not required for MVP but recommended later.

User generated facts

Community voting

Leaderboards

Knowledge battles

AI generated quizzes

Topic specific feeds

------------------------------------------------------------------------

# 12. Success Metrics

Key analytics metrics to track.

Daily active users

Session length

Cards viewed per session

Quiz accuracy

Retention rate

------------------------------------------------------------------------

# 13. Recommended MVP Roadmap

Phase 1 UI polish + animations

Phase 2 Add quiz cards

Phase 3 Add XP system

Phase 4 Add daily challenge

Phase 5 Content expansion

Phase 6 Beta release

------------------------------------------------------------------------

# 14. Final Goal

The long‑term vision is to create a **knowledge discovery feed** where
users:

scroll\
learn\
interact\
compete

Learning should feel like **casual scrolling**, not studying.
