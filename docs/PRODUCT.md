# KFinder Product Principles

This document says who KFinder is for, what it stands for, and what it won't do.
Use it to make product decisions, including when an AI agent is doing the work.

It doesn't track features or their order. Those live in
[GitHub issues](https://github.com/robertwtucker/kfinderapp-ios/issues).

## Who it's for

KFinder is for people on warfarin or a similar anti-coagulation therapy who
need to keep their Vitamin K intake consistent and their PT/INR tests on
schedule.

It's a companion for daily life between appointments. The person using it
already has a care team that sets their treatment.

Design for people on warfarin and similar Vitamin K antagonists only. Many newer
anticoagulants don't require Vitamin K tracking or INR tests. Others are welcome
to use the food search, but their needs don't drive decisions.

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

The target is a level to stay near, not a limit to stay under. Consistent intake
is the goal. High Vitamin K foods aren't bad, and the app shouldn't imply that
they are.

### Inform, don't advise

KFinder shows numbers and their source. It doesn't diagnose, recommend a dose,
or tell someone to change their treatment.

- Targets and ranges come from the user, not from KFinder. The one recommended
  value it offers is the FDA Daily Value for Vitamin K, used as the default
  daily target and cited in the app.
- For INR results, the app can record them, show trends, and say when a value is
  outside the range the user entered. It never says why that happened or what to
  do, beyond contacting their care team.

### Be honest about the data

- Nutrient data comes from USDA FoodData Central, and the app says so.
- Missing data, a failed search, and no results are different
  things. Never show one as another.
- Always make clear what amount a number describes, such as 100 g or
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
- Never delete or replace something the user created, including a
  reminder, without asking.
- Analytics only show how the app is used, to help decide what to work on next.
  They never include the specifics: foods, Vitamin K totals, INR values, and
  notes never go to analytics or any KFinder server.
- Search terms go to FoodData Central only to run the search.

### Stay current with iOS

Support each major iOS release within about 60 days of general availability.
Prefer Apple's built-in frameworks and patterns. Raise the minimum iOS version
when there's a clear benefit.

## What KFinder won't do

- Give medical advice or dosing guidance.
- Replace a care team, or present itself as a medical device.
- Become a general calorie, macro, or diet tracker.
- Add family sharing or multi-user accounts.
- Require a KFinder account or run a backend server.
- Show ads or charge for the app.

## When principles conflict

The higher one wins:

1. Safety and honesty of what's shown
2. Privacy and control of the user's data
3. Speed of everyday use
4. Breadth of features
5. Visual polish

## When to ask first

An agent can decide anything these principles clearly settle. Ask
Robert before a change that would:

- Change how health information is worded, colored, or calculated
- Send data anywhere new, or collect more of it
- Delete or migrate user data
- Add something listed under "What KFinder won't do"
- Go against a principle here, or make a call these principles don't cover
