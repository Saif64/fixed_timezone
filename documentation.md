# TrueTime Architecture Documentation

## Overview
**TrueTime** is a robust time-keeping solution designed to provide accurate **Asia/Dhaka** time regardless of the user's device settings (Timezone, Date, or Time). It relies on **NTP (Network Time Protocol)** to fetch the "True" time from the internet and uses a monotonic clock to track time progression locally.

## How It Works (The Flow)

The system works in two main phases: **Initialization** and **Access**.

### 1. Initialization (App Start)
When the app launches, `TrueTime.init()` is called. It stalls the app startup until it fetches the secure time from Google's NTP servers.

### 2. Time Access (Synchronous)
Once initialized, `TrueTime.nowDhaka` calculates the current time instantly using a derivation formula:
> `Current Time = Anchor Time (from NTP) + Elapsed Time (Stopwatch)`

### Architecture Chart

```mermaid
sequenceDiagram
    participant App as Main App
    participant TT as TrueTime Service
    participant NTP as time.google.com
    participant SW as Stopwatch (Monotonic)

    Note over App, TT: Phase 1: Initialization
    App->>TT: await init()
    activate TT
    TT->>NTP: Request Time (UDP Port 123)
    NTP-->>TT: Return Accurate UTC Time
    TT->>TT: Set _anchorTime = UTC Time
    TT->>SW: start()
    deactivate TT
    App->>App: runApp()

    Note over App, TT: Phase 2: Runtime Usage
    loop Every Second / User Action
        App->>TT: nowDhaka
        TT->>SW: get elapsed()
        TT->>TT: Calculate: _anchorTime + elapsed
        TT->>TT: Convert to Asia/Dhaka
        TT-->>App: Return Fixed DateTime
    end
```

## Core Components

### `TrueTime` (Singleton)
The heart of the solution. It ensures there is only one source of truth for time in the app.

| Component | Responsibility |
| :--- | :--- |
| **`_anchorTime`** | The "True" UTC time captured from the server at the exact moment of initialization. |
| **`_stopwatch`** | A **monotonic clock** that measures the exact duration passed since `_anchorTime` was set. It is unaffected by device time changes. |
| **`nowDhaka`** | A synchronous getter that combines the Anchor + Stopwatch to give you the current time. |

## Usage Guide

### 1. Initialization
You **MUST** initialize the service in your `main()` function before running the app. This ensures the app doesn't start until we have the secure time.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Blocks app start until secure time is fetched
  await TrueTime().init();

  runApp(const MyApp());
}
```

### 2. Accessing Time
Replace all instances of `DateTime.now()` with `TrueTime().nowDhaka`.

```dart
// OLD (Unsafe)
DateTime now = DateTime.now(); 

// NEW (Secure)
DateTime now = TrueTime().nowDhaka;

// If you need UTC
DateTime utcNow = TrueTime().nowUtc;
```

## Safety & Constraints

### Why is it Safe?
*   **Tamper Proof**: Even if the user changes their date to the year 2050 while the app is running, `_stopwatch` only knows that "5 minutes have passed". The calculation `ServerTime + 5 mins` remains accurate.
*   **Timezone Proof**: We calculate the time based on UTC and explicitly convert it to `Asia/Dhaka`. The device's local timezone setting (e.g., EST or PST) is completely ignored.

### The "Catch" (Requirements)
1.  **Strict Online Requirement**: The app **MUST** have internet access on launch to fetch the initial NTP time.
2.  **UDP Traffic**: The sync uses UDP Port 123. Extremely restrictive corporate firewalls might block this (rare for standard mobile data/home WiFi).
