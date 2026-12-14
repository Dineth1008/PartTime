# ⚡ PartTime.lk — Daily Part-Time Jobs App (Sri Lanka)

**PartTime.lk** is a cross-platform mobile and web application built with **Flutter** and **Supabase** that connects job seekers in Sri Lanka with daily and short-term part-time job opportunities across districts.

---

## ✨ Key Features

- **📍 District-Based Job Feed:** Browse daily part-time jobs filtered by Sri Lankan districts (Colombo, Gampaha, Matara, Kandy, Galle, etc.).
- **🔍 Smart Search & Multi-Filtering:** Filter opportunities by job category, daily payment rate, and date.
- **🚨 Urgent / Today Pinning:** High-priority daily jobs are pinned at the top with clear status badges.
- **🍱 Perk & Payment Tags:** Instant visibility on payment methods (*Daily Cash*, *Bank Transfer*) and benefits (*Meals Provided*, *Transport Provided*).
- **📞 One-Tap Call & WhatsApp Apply:** Contact employers directly via phone call or pre-filled WhatsApp application messages.
- **🔖 Saved Jobs:** Bookmark jobs locally to review or apply later.
- **🔐 Role-Based Access & Admin Posting:** Protected job posting workflow powered by Supabase Authentication and Row Level Security (RLS).

---

## 🛠️ Tech Stack

- **Frontend:** Flutter (Dart)
- **Backend & Database:** Supabase (PostgreSQL + Auth + RLS)
- **Push Notifications:** OneSignal (District-wise alerts)
- **Local Storage:** Shared Preferences
- **External Actions:** `url_launcher` (Direct Call & WhatsApp integration)

---

## 📂 Project Structure

```text
lib/
├── main.dart              # App entry point, Supabase initialization & theme setup
├── screens/               # Home feed, Job details, Saved jobs, and Auth/Admin screens
├── widgets/               # Reusable job cards, filter chips, and status badges
└── models/                # Data models for job listings
