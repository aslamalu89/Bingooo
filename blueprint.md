# Blueprint: Real-Time Bingo

This document outlines the plan, features, and design for the Real-Time Bingo application.

## 1. Overview

Real-Time Bingo is a multiplayer game where players can join a game room and play Bingo together. The game state is synchronized in real-time using Firebase.

## 2. Core Features

*   **Create Game:** A player can create a new game room, which generates a unique Room ID.
*   **Join Game:** Other players can join an existing game room using the Room ID.
*   **Real-Time Number Calling:** A "caller" (the creator of the room) will draw numbers, and these numbers will be broadcast to all players in the room in real-time.
*   **Bingo Card:** Each player gets a randomly generated 5x5 Bingo card.
*   **Marking Numbers:** Players can tap on the numbers on their card as they are called.
*   **Bingo Detection:** The app will automatically detect when a player has a "Bingo" (a full row, column, or diagonal).
*   **Winner Declaration:** When a player gets a Bingo, they are declared the winner, and the game ends for everyone in that room.
*   **Light/Dark Mode:** A theme toggle will allow users to switch between light and dark modes.

## 3. Technical Design

*   **Frontend:** Flutter
*   **Backend & Real-Time Sync:** Firebase Realtime Database
*   **Navigation:** `go_router` for declarative routing.
*   **State Management:** `provider` for theme management.
*   **Styling:** Material 3 with `google_fonts`.

## 4. Implementation Details

*   **`FirebaseService` (`lib/src/services/firebase_service.dart`):** Manages all interactions with the Firebase Realtime Database, including creating/joining games, calling numbers, marking numbers, and checking for a winner.
*   **`HomePage` (`lib/src/home_page.dart`):** The entry point of the app, allowing users to create or join a game room. It uses the `FirebaseService` to interact with the database.
*   **`GamePage` (`lib/src/game_page.dart`):** The main game screen. It uses a `StreamBuilder` to listen for real-time updates from Firebase and displays the game state, including the Bingo card and called numbers. It also handles winner announcements.
*   **`BingoCard` Widget (`lib/src/widgets/bingo_card.dart`):** A reusable widget that displays the 5x5 Bingo grid. It highlights called numbers and allows players to tap on numbers to mark them.
*   **`blueprint.md`:** This file, which documents the project's features and implementation.

## 5. Deployment

The application has been successfully deployed to Firebase Hosting. The web build includes the necessary Firebase SDK scripts in `web/index.html` to ensure proper initialization in a web environment.
