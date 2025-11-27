# Workout Companion iOS App

A fully functional workout training companion iOS app built with SwiftUI and SwiftData. Track your fitness journey with a comprehensive workout planning, logging, and analysis system.

## Features

### 🏋️ Weekly Workout Planning
- Plan workouts for the entire week
- Multiple workout types: Weight Training, Running, Cycling, Yoga, Hot Yoga, HIIT, Cardio, Flexibility
- Customizable focus areas: Upper Body, Lower Body, Full Body, Core, Cardio, Flexibility, Endurance, Strength
- Visual weekly calendar view with easy navigation

### 💪 Workout Builder
- **Pre-built Templates**: Lower Body Circuit, Upper Body Push, Upper Body Pull, Full Body HIIT, Core Crusher
- **Custom Workouts**: Build completely custom workouts from scratch
- **Exercise Library**: 50+ pre-defined exercises across all categories
- **Custom Exercises**: Add your own exercises
- Set target sets, reps, weight, duration, and rest time for each exercise
- Drag and drop to reorder exercises

### 🎯 Smart Exercise Selection
- **Recommended Exercises**: Based on your workout history
- Category filtering: Chest, Back, Shoulders, Arms, Legs, Core, Cardio, Flexibility
- Search functionality
- Quick exercise addition

### 📊 Active Workout Logging
- Real-time workout tracking
- Set-by-set logging with weight and reps
- Progress tracking during workout
- Timer and workout duration tracking
- Notes for each workout
- Visual progress indicator

### 📅 Monthly Calendar View
- Calendar grid showing all logged workouts
- Visual indicators for workout days
- Detailed workout history
- View specific workout details for any day
- Workout statistics and metrics

### ⌚ Apple Integration
- **HealthKit Integration**: Sync workouts with Apple Health
- **Apple Watch Support**: Import workouts from Apple Watch
- **Health Data**: Track calories burned, heart rate, and more
- **Sign in with Apple**: Secure authentication

### 👤 User Profile
- Workout statistics and analytics
- Total workouts, duration, and calories burned
- Weekly workout count
- Workout type breakdown
- Health app connection status
- User account management

### 🔐 Authentication
- Sign in with Apple
- Email and password authentication
- Secure user data storage

## Technical Stack

- **Framework**: SwiftUI
- **Data Persistence**: SwiftData (iOS 17+)
- **Authentication**: Sign in with Apple + Custom Auth
- **Health Integration**: HealthKit
- **Minimum iOS Version**: iOS 17.0
- **Language**: Swift 5.0

## Project Structure

```
WorkoutCompanion/
├── WorkoutCompanionApp.swift          # App entry point
├── Models/
│   ├── User.swift                     # User data model
│   ├── Workout.swift                  # Workout data model
│   ├── Exercise.swift                 # Exercise data model
│   ├── WorkoutLog.swift               # Workout logging model
│   └── WorkoutTemplate.swift          # Template model
├── Managers/
│   ├── AuthenticationManager.swift    # Auth logic
│   └── HealthKitManager.swift         # HealthKit integration
└── Views/
    ├── AuthenticationView.swift       # Login/signup
    ├── MainTabView.swift              # Main tab navigation
    ├── WeeklyPlannerView.swift        # Weekly workout planner
    ├── WorkoutBuilderView.swift       # Workout creation
    ├── TemplatePickerView.swift       # Template selection
    ├── ExercisePickerView.swift       # Exercise selection
    ├── WorkoutDetailView.swift        # Workout details
    ├── ActiveWorkoutView.swift        # Workout list
    ├── ActiveWorkoutSessionView.swift # Active workout tracking
    ├── CalendarView.swift             # Monthly calendar
    ├── WorkoutLogDetailView.swift     # Workout log details
    └── ProfileView.swift              # User profile
```

## Setup Instructions

### Prerequisites
- Xcode 15.0 or later
- macOS Sonoma 14.0 or later
- Apple Developer account (for Sign in with Apple and HealthKit)
- iOS 17.0+ device or simulator

### Installation

1. Clone or download this repository

2. Open `WorkoutCompanion.xcodeproj` in Xcode

3. **Configure Signing**:
   - Select the WorkoutCompanion target
   - Go to "Signing & Capabilities"
   - Select your development team
   - Xcode will automatically provision the app

4. **Enable Capabilities**:
   The following capabilities are already configured in the entitlements file:
   - HealthKit
   - Sign in with Apple

   Ensure they are enabled in Xcode under "Signing & Capabilities"

5. **Configure Bundle Identifier** (if needed):
   - Change the bundle identifier in the project settings
   - Update it in `Info.plist` if necessary

6. **Build and Run**:
   - Select your target device or simulator
   - Press Cmd+R to build and run

### First Launch

1. **Grant Permissions**:
   - Allow HealthKit access when prompted
   - This enables workout syncing with Apple Health

2. **Sign In**:
   - Use "Sign in with Apple" for quick setup
   - Or create an account with email and password

3. **Start Planning**:
   - Navigate to the "Plan" tab
   - Add your first workout using templates or custom builder

## Usage Guide

### Planning a Workout

1. Go to the **Plan** tab
2. Tap the **+** button in the top right
3. Choose **Use Template** or create a **Custom Workout**
4. Fill in workout details:
   - Name, Type, Focus Area
   - Scheduled Date
   - Duration
5. Add exercises using the **Add Exercise** button
6. Tap **Save**

### Starting a Workout

1. Go to the **Workout** tab
2. Tap on a scheduled workout or **Quick Start**
3. For each exercise:
   - Log actual reps and weight for each set
   - Mark sets as complete ✓
4. Navigate through exercises with **Previous/Next**
5. Add notes and tap **Save Workout** when finished

### Viewing History

1. Go to the **History** tab
2. Browse the monthly calendar
3. Tap any date to see workouts
4. Tap a workout card to view detailed statistics
5. Use the sync button to import Apple Watch workouts

### Profile & Settings

1. Go to the **Profile** tab
2. View your workout statistics
3. Connect to Apple Health
4. Manage account settings
5. Sign out

## Pre-loaded Workout Templates

### Lower Body Circuit
- Squat (4×8)
- Deadlift (4×6)
- Leg Press (3×12)
- Leg Curl (3×12)
- Calf Raise (3×15)
- Stair Climber (10 min)

### Upper Body Push
- Bench Press (4×8)
- Overhead Press (4×8)
- Incline Bench Press (3×10)
- Lateral Raise (3×12)
- Tricep Dip (3×10)

### Upper Body Pull
- Pull-ups (4×8)
- Barbell Row (4×8)
- Lat Pulldown (3×10)
- Bicep Curl (3×12)
- Hammer Curl (3×12)

### Full Body HIIT
- Burpees (3×15)
- Mountain Climbers (3×20)
- Jump Rope (3×60s)
- Push-ups (3×15)
- Squat (3×20)

### Core Crusher
- Plank (3×60s)
- Russian Twist (3×20)
- Leg Raises (3×15)
- Crunches (3×20)
- Mountain Climbers (3×20)

## Exercise Library

The app includes 50+ exercises across categories:
- **Chest**: Bench Press, Incline Press, Dumbbell Fly, Push-ups, Cable Crossover
- **Back**: Deadlift, Pull-ups, Barbell Row, Lat Pulldown, T-Bar Row
- **Shoulders**: Overhead Press, Lateral Raise, Front Raise, Rear Delt Fly
- **Arms**: Bicep Curl, Hammer Curl, Tricep Dip, Tricep Extension
- **Legs**: Squat, Leg Press, Lunges, Leg Curl, Calf Raise, Romanian Deadlift
- **Core**: Plank, Crunches, Russian Twist, Leg Raises, Mountain Climbers
- **Cardio**: Treadmill, Stair Climber, Rowing Machine, Elliptical, Cycling

## Design Inspiration

This app is inspired by **Strava**'s clean, intuitive interface with:
- Bold, colorful headers
- Card-based layouts
- Clear data visualization
- Easy navigation
- Activity tracking focus
- Social-ready statistics

## Future Enhancements

Potential features for future versions:
- [ ] Workout streaks and achievements
- [ ] Progress photos
- [ ] Exercise form videos
- [ ] Social sharing
- [ ] Personal records (PR) tracking
- [ ] Workout programs (4-week, 8-week plans)
- [ ] Exercise substitutions
- [ ] Rest day suggestions
- [ ] Nutrition tracking
- [ ] Apple Watch companion app

## Troubleshooting

### HealthKit Not Working
- Ensure HealthKit capability is enabled in project settings
- Check that Info.plist includes health usage descriptions
- Verify you're testing on a real device (HealthKit doesn't work in simulator for some features)

### Sign in with Apple Not Working
- Ensure Sign in with Apple capability is enabled
- Configure your bundle identifier in Apple Developer portal
- Test on a real device with an Apple ID signed in

### App Won't Build
- Ensure you're using Xcode 15+ and iOS 17+ SDK
- Clean build folder (Cmd+Shift+K)
- Verify all Swift files are included in target membership

## License

This project is provided as-is for educational and personal use.

## Support

For issues, questions, or feature requests, please create an issue in the repository.

---

**Enjoy your fitness journey with Workout Companion! 💪🏃‍♂️🧘‍♀️**