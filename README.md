//
//  README.md
//  TaskManager
//
//  Created by Created by Kgalalelo Molaudzi on 2025/08/03
//
Instructions
------------

Follow these steps to set up, build, and run the Task Manager iOS app on your Mac.

Prerequisites
-------------

- macOS: Version 12.0 (Monterey) or newer
- Xcode: Version 15.0 or newer (download from the Mac App Store)
- iOS SDK: iOS 13.0 or newer (included with Xcode)
- CocoaPods: Version 1.10.0 or newer (required for FSCalendar)
- Git: Needed if cloning the project from a repository
- Apple Developer Account: Optional — needed only for running the app on a physical device

Setup
-----

1. Go to the project folder:
   cd /path/to/TaskManagerApp

2. Install CocoaPods (skip if already installed):
   sudo gem install cocoapods

3. Check the Podfile:
   Make sure your Podfile contains:
   
   platform :ios, '13.0'

   target 'TaskManagerApp' do
     use_frameworks!
     pod 'FSCalendar'
   end

4. Install project dependencies:
   pod install

Open the Project
----------------

Open the project workspace in Xcode:
   open TaskManagerApp.xcworkspace

Or open it through Xcode: File > Open > TaskManagerApp.xcworkspace

Configure Code Signing
----------------------

1. Select the TaskManagerApp target in Xcode.
2. Go to Signing & Capabilities.
3. Set Team to your Apple Developer account (or “None” if using only the simulator).
4. Make sure the Bundle Identifier is unique (for example: com.yourname.TaskManagerApp).
5. Enable Automatically manage signing or select a provisioning profile manually.

Build and Run
-------------

1. Select a target device:
   - Pick a simulator (e.g., iPhone 15 Pro with iOS 18)
   - Or connect an iOS device running iOS 13.0 or newer

2. Build the project:
   - Press Cmd + B, or
   - Go to Product > Build

   Fix any build errors if they appear (for example, missing pods or signing issues).

3. Run the app:
   - Press Cmd + R, or
   - Click the Run (play) button in Xcode

   The app should launch in the simulator or on your device.

Test the App
------------

- Task List: View, filter, select, or delete tasks.
- Add Task: Create a task with a title, description, due date, priority, and status.
- Task Details: View and edit task details.
- Calendar: Check tasks in a monthly calendar view.

Troubleshooting
---------------

CocoaPods:
- If pod install fails, update CocoaPods:
  sudo gem install cocoapods
- Verify Ruby version:
  ruby -v

Build issues:
- Confirm all files are in the correct place.
- Make sure pod install ran successfully.

Accessibility:
- Use Xcode’s Accessibility Inspector to test your UI.
- Check VoiceOver support for correct navigation and grouping.

Dependencies
------------

- FSCalendar (installed using CocoaPods)

