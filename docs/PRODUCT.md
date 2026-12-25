# KFinder Product Principles

This document says who KFinder is for, what it stands for, and what it won't do.
Use it to make product decisions, including when an AI agent is doing the work.

It doesn't track features or their order. Those live in
[GitHub issues](https://github.com/robertwtucker/kfinderapp-ios/issues).

> **Status: draft.** Items marked _Proposed_ are inferred from the app's current
> behavior and haven't been confirmed. Open questions are marked **Q1** to
> **Q6**, each with a suggested answer.

## Who it's for

KFinder is for people on anti-coagulation therapy, especially warfarin, who
need to keep their Vitamin K intake consistent and their PT/INR tests on
schedule.

It's a companion for daily life between appointments. The person using it
already has a care team that sets their treatment.

> **Q1. Is anyone else in scope?** Many newer anticoagulants don't require
> Vitamin K tracking or INR tests. _Suggested: design for warfarin (and similar
> Vitamin K antagonists) only. Others can use the food search, but their needs
> don't drive decisions._

## What it's for

KFinder helps people understand and actively manage their Vitamin K intake
alongside their testing schedule.

Finding a food's Vitamin K content is the start. The long-term value is quick,
repeated daily logging of real portions, so people can see how what they eat
adds up against a personal target.

It's working when someone can find or recall a food they actually eat, pick a
realistic portion, log it, and see right away what it did to their day.

## Principles

### Vitamin K against the user's target comes first

The core signal is Vitamin K relative to the user's daily target. Favor work
that helps people reach, see, or trust that signal. Other nutrients are
supporting detail. Visual polish is optional.

> **Q2. Is the target a level to stay near, or a limit to stay under?** The
> README promises _consistent_ intake, but the food lists color foods from green
> (low) to red (75% or more of the target), which reads as "avoid this."
> _Suggested: a level to stay near. High Vitamin K foods aren't bad, and the app
> shouldn't imply that they are._

### Inform, don't advise

KFinder shows numbers and their source. It doesn't diagnose, recommend a dose,
or tell someone to change their treatment. Targets and ranges belong to the user
and their care team.

> **Q3. How far can the app go with INR results?**
> [#90](https://github.com/robertwtucker/kfinderapp-ios/issues/90) proposes
> coloring and warnings against a therapeutic range. _Suggested: record results,
> show trends, and say when a value is outside the range the user entered. Never
> say why it happened or what to do, beyond contacting their care team._

### Be honest about the data

- Nutrient data comes from USDA FoodData Central, and the app says so.
- _Proposed:_ Missing data, a failed search, and no results are different
  things. Never show one as another.
- _Proposed:_ Always make clear what amount a number describes, such as 100 g or
  a chosen portion.

### Keep repeat use fast

People eat many of the same foods over and over. Logging one of them should take
very little effort, and the foods that matter should work well offline.

### Favorites and Recents are different things

- **Favorites** are chosen by the user and long-lived. They're worth storing in
  full so that repeat use needs few or no API calls.
- **Recents** are a short history of what the user looked up. They stay
  lightweight and strictly limited.

### Respect the user's data and storage

- User data stays on the user's devices and in their own iCloud account.
- iCloud storage may be something the user pays for. Don't fill it with data
  they didn't choose to keep.
- _Proposed:_ Never delete or replace something the user created, including a
  reminder, without asking.

> **Q4. Is this a firm privacy promise?** Analytics currently record only that
> the app launched and that a reminder was added or edited. _Suggested: yes.
> Foods, Vitamin K totals, INR values, and notes never go to analytics or any
> KFinder server. Search terms go to FoodData Central only to run the search._

### Stay current with iOS

Support each major iOS release within about 60 days of general availability.
Prefer Apple's built-in frameworks and patterns. Raise the minimum iOS version
when there's a clear benefit.

## What KFinder won't do

- Give medical advice or dosing guidance.
- Replace a care team, or present itself as a medical device.

> **Q5. Which of these are also off the table?** _Suggested: rule out all four._
>
> - General calorie, macro, or diet tracking
> - Family sharing or multi-user accounts
> - A KFinder account or backend server
> - Ads, or charging for the app (it's free today)

## When principles conflict

> **Q6. What order should win?** _Suggested:_
>
> 1. Safety and honesty of what's shown
> 2. Privacy and control of the user's data
> 3. Speed of everyday use
> 4. Breadth of features
> 5. Visual polish

## When to ask first

_Proposed._ An agent can decide anything these principles clearly settle. Ask
Robert before a change that would:

- Change how health information is worded, colored, or calculated
- Send data anywhere new, or collect more of it
- Delete or migrate user data
- Add something listed under "What KFinder won't do"
- Go against a principle here, or depend on an open question
