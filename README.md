
This README focuses on getting a known-good local build and run on Windows, plus guardrails for deterministic development.
Current Review May 16, 2027

Current Build Status, uncompleted tasks, upcoming build plan

This repo is a Flutter salon scheduling application for “NStyle by Toney.” It is built as a local-first scheduler with two user modes: Admin/Stylist and Client. The README states the intent clearly: salon scheduling workflows for appointments, calendar views, services, and client/staff management, with a Windows-first developer experience.

The current implementation is not a cloud-backed production scheduler yet. It is a working local Flutter app scaffold that stores data in shared_preferences, using JSON keys for services, appointments, availability, and client profile details. The secondary README explicitly describes it as “local-first,” with future Firebase integration planned by swapping LocalSchedulingRepository for a Firebase-backed repository.

Architecturally, this is a simple layered Flutter app: main.dart initializes SharedPreferences, creates LocalSchedulingRepository, seeds starter data, then injects the repository into the app through NStyleApp. The app shell uses MaterialApp.router, a custom theme, and an InheritedWidget called AppRepository to expose the scheduling repository to screens. Routing is handled by go_router with a landing page, an Admin shell, and a Client shell.

Functionally, the Admin side includes Schedule, Services, Availability, and Insights. The schedule screen shows a calendar, lists appointments for the selected day, and allows appointments to be marked completed or cancelled. The services screen allows editing service duration, price, and buffer time. The availability screen supports weekly hours, breaks, closed days, custom exception dates, and deletion of exceptions. The insights screen calculates daily booked minutes, revenue, and revenue by service type.

Functionally, the Client side includes booking, appointment viewing, and profile storage. The booking screen lets a client pick a service, select a date, view generated available time slots, and book an appointment. Client profile details are saved locally as name and phone through ClientProfileStore. The “My Appointments” screen searches the next thirty days and filters appointments by the saved client name.

The core domain model is straightforward. There are models for Appointment, Service, and Availability. Appointments have status values of booked, cancelled, and completed. Services currently cover haircut, haircut plus wash, perm, and color. Availability supports weekly rules, breaks, and date exceptions.

The scheduling engine is basic but real. generateAvailableSlots checks the selected day, date exceptions, weekly availability, breaks, existing booked appointments, service duration, and buffer time. It generates candidate slots every fifteen minutes and excludes conflicts. There is at least one test file validating slot generation behavior.

The dependency stack confirms it is a Flutter app using go_router, intl, shared_preferences, table_calendar, and time_planner. The repo includes the standard Flutter platform folders for Android, iOS, Linux, macOS, web, and Windows, and GitHub reports Dart as the dominant language at sixty-one percent.

What it is not yet: it is not connected to Firebase, not connected to Google Calendar, not connected to payments, not authenticated, not multi-staff, not multi-device synced, and not production-secure. The current storage layer is local device storage. That means appointments are not shared across devices or users unless a future backend is added.

My read: this is a strong early MVP foundation for a salon scheduler. It already has the correct separation point for future backend migration because the UI depends on a SchedulingRepository interface rather than directly hardcoding storage everywhere. That is the best architectural decision in the repo. The next serious upgrade should be Firebase/Auth/Firestore or Supabase, then conflict-safe booking, admin authentication, client identity, staff/service mapping, and calendar/payment integrations.

Bottom line: this repo is a local-first Flutter MVP for NStyle by Toney salon scheduling, with admin scheduling controls, client self-booking, local persistence, basic slot generation, and a clean repository seam for future cloud migration. It is not finished SaaS yet, but the skeleton is pointed in the right direction.

# NStyle by Toney Scheduler (Flutter)

NStyle by Toney Scheduler is a Flutter application intended to support salon scheduling workflows (appointments, calendar views, services, and client/staff management) with a Windows-first developer experience and clean, repeatable builds.


---

## Quickstart (Windows)

### Prerequisites

- Windows ten or Windows eleven
- Git
- Flutter SDK installed and on PATH
- Visual Studio (Desktop development with C++) for Windows builds

Verify your toolchain:

```powershell
cd "G:\nstyle_by_toney"
flutter doctor -v

----------------------------------------------------------


