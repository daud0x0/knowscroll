# Knowledge Scroll App --- Product & Technical Plan

Version: 1.0 Platform: Flutter (iOS + Android)

------------------------------------------------------------------------

# 1. Product Vision

Create a mobile app that delivers **micro‑learning through a vertical
scrolling feed**, similar to TikTok's interaction model but focused on
short knowledge units.

Users scroll through quick learning cards such as:

-   Word meanings
-   Science facts
-   Philosophy quotes
-   Mini quizzes
-   True/false questions
-   Short explanations

Each item should take **3--8 seconds** to consume.

Goal: - Encourage habit-forming learning - Deliver short bursts of
useful knowledge - Provide gamified engagement

------------------------------------------------------------------------

# 2. Core Product Principles

## 2.1 Micro Content

Each content card must contain: - One idea only - Minimal reading -
Instant interaction

## 2.2 Speed

Users must reach content within **1 second** of opening the app.

## 2.3 Interaction

Every card must trigger some user action: - Tap - Guess - Vote -
Reveal - Swipe

## 2.4 Progress Feedback

Users must feel progress through: - Streaks - XP - Levels - Topic
mastery

------------------------------------------------------------------------

# 3. Content Types

## 3.1 Word Cards

Structure: - Word - Guess meaning - Reveal explanation - Example
sentence

Example: Word: Ephemeral\
Meaning: lasting a very short time

Fields: - id - word - definition - example - difficulty

------------------------------------------------------------------------

## 3.2 Fact Cards

Structure: - Short fact headline - Optional explanation - Source

Example: Fact: Octopuses have three hearts.

Fields: - id - fact - explanation - category - source

------------------------------------------------------------------------

## 3.3 Quiz Cards

Structure: - Question - Multiple choices - Correct answer - Explanation

Fields: - id - question - options\[\] - correct_option - explanation -
category

------------------------------------------------------------------------

## 3.4 True / False Cards

Fields: - id - statement - correct_answer - explanation - category

------------------------------------------------------------------------

## 3.5 Philosophy Cards

Fields: - id - quote - author - explanation - category

------------------------------------------------------------------------

# 4. User Features

## 4.1 Infinite Feed

Main screen: - Vertical swipe - Full-screen cards - Instant loading

Feed behavior: - Swipe up = next - Swipe down = previous

------------------------------------------------------------------------

## 4.2 Content Interaction

Possible interactions:

Tap to reveal answer\
Tap option in quiz\
Hold to save card\
Long press to share

------------------------------------------------------------------------

## 4.3 Save System

Users can save content.

Saved sections: - Saved Facts - Saved Words - Saved Quizzes

Data fields: - user_id - card_id - saved_at

------------------------------------------------------------------------

## 4.4 Collections

Users create folders:

Examples: - Cool Words - Mind Blowing Facts - Philosophy

------------------------------------------------------------------------

## 4.5 Daily Streak

Track consecutive learning days.

Reward examples: - XP bonus - Achievement badges

------------------------------------------------------------------------

## 4.6 XP System

Users gain XP for: - Answering quiz - Viewing cards - Completing daily
challenge

XP Example:

View card → +1 XP\
Correct quiz → +5 XP\
Daily challenge → +20 XP

------------------------------------------------------------------------

## 4.7 Level System

Levels based on XP.

Example:

Level 1: 0--100 XP\
Level 2: 100--300 XP\
Level 3: 300--700 XP

------------------------------------------------------------------------

## 4.8 Topic Selection

Users choose interests:

-   Science
-   Psychology
-   Philosophy
-   Vocabulary
-   History
-   Technology
-   Random

Used for feed personalization.

------------------------------------------------------------------------

# 5. UI Design

## 5.1 Navigation Structure

Bottom Navigation:

Home\
Topics\
Streak\
Saved\
Profile

------------------------------------------------------------------------

## 5.2 Feed Screen

Layout:

Top: Category tag

Center: Main content

Bottom: Interaction buttons

Example buttons: - Like - Save - Share

------------------------------------------------------------------------

## 5.3 Card Design

Rules:

-   Large typography
-   One concept per screen
-   Minimal UI elements
-   High contrast text

------------------------------------------------------------------------

## 5.4 Color System

Use minimal palette:

Primary color\
Secondary accent\
Background color

Modes: - Light Mode - Dark Mode

------------------------------------------------------------------------

# 6. Animations

Use small animations for engagement:

-   Answer reveal animation
-   XP increase animation
-   Streak flame animation
-   Card swipe transition

Recommended Flutter packages:

-   animations
-   lottie
-   flutter_animate

------------------------------------------------------------------------

# 7. Backend Architecture

Recommended stack:

Backend: Supabase / Firebase

Features needed: - Authentication - Database - Analytics - Push
notifications

------------------------------------------------------------------------

# 8. Database Schema

Tables:

users

fields: - id - username - email - xp - level - streak_count - created_at

cards

fields: - id - type - content_json - category - difficulty - created_at

user_progress

fields: - id - user_id - card_id - answered_correct - viewed_at

saved_cards

fields: - id - user_id - card_id - saved_at

------------------------------------------------------------------------

# 9. Flutter Architecture

Recommended architecture:

Clean Architecture

Layers:

Presentation\
Application\
Domain\
Data

State Management:

Recommended: Riverpod or Bloc

------------------------------------------------------------------------

# 10. Flutter Screens

1.  Splash Screen
2.  Onboarding
3.  Topic Selection
4.  Home Feed
5.  Quiz Result Popup
6.  Saved Content
7.  User Profile
8.  Streak Dashboard
9.  Settings

------------------------------------------------------------------------

# 11. MVP Scope

For first version build only:

Feed\
3 content types: - fact - quiz - word

Basic XP system

Save feature

User login

Topic selection

------------------------------------------------------------------------

# 12. Analytics

Track:

-   session length
-   cards viewed
-   quiz accuracy
-   retention rate
-   daily active users

------------------------------------------------------------------------

# 13. Growth Features (Later)

Community content submission

Leaderboards

Daily challenge mode

Friends system

Knowledge battles

AI generated quizzes

------------------------------------------------------------------------

# 14. Monetization

Options:

Ads (light)

Premium subscription

Premium features:

Unlimited challenges\
Advanced stats\
Ad-free experience

------------------------------------------------------------------------

# 15. Development Roadmap

Phase 1 --- Research Define content structure

Phase 2 --- UI Prototype Flutter UI only

Phase 3 --- Backend Database + API

Phase 4 --- Core Features Feed + quizzes

Phase 5 --- Gamification XP + streaks

Phase 6 --- Beta Launch 100--500 users

Phase 7 --- Feedback Iteration

------------------------------------------------------------------------

# 16. Success Metrics

Key metrics:

Daily Active Users

Average session time

Cards viewed per session

User retention

------------------------------------------------------------------------

# 17. Long-Term Vision

Transform the platform into a **knowledge discovery network** where
users:

-   learn through scrolling
-   create content
-   share knowledge
-   compete in quizzes
