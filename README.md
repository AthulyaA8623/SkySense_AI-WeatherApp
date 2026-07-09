# SkySense AI 🌤️ 🧠

SkySense AI is an intelligent, agentic weather application that goes beyond simple forecasts. By combining a beautifully designed cross-platform mobile frontend with a powerful AI orchestration backend, SkySense AI delivers highly contextual and intelligent meteorological insights. 

### 🏗️ System Architecture
The repository is split into two primary components:

* **`skysense_ai` (Frontend)**: A stunning, glassmorphism-inspired mobile application built with **Flutter**. It leverages Riverpod for state management, Lottie & Flutter Animate for micro-animations, and Geolocator to provide localized weather experiences.
* **`skysense_api` (Backend)**: A robust **Node.js/Express** service that serves as the "brain" of the operation. It utilizes **LangGraph** and `@google/genai` to orchestrate complex LLM workflows and agentic reasoning. It also implements Retrieval-Augmented Generation (RAG) using **PostgreSQL + pgvector** for document ingestion and semantic search capabilities. 

### ✨ Key Technologies
- **Mobile**: Flutter, Riverpod, Glass Kit, Dio
- **API**: Node.js, Express, LangGraph, Google Gemini
- **Data & AI**: PostgreSQL, pgvector, LangChain, RAG

### 🚀 Getting Started

#### Prerequisites
- Flutter SDK (for mobile)
- Node.js (v18+)
- PostgreSQL with `pgvector` extension installed

#### Backend Setup (`skysense_api`)
1. Navigate to the API folder: `cd skysense_api`
2. Install dependencies: `npm install`
3. Set up your `.env` file based on the required keys (e.g. `GEMINI_API_KEY`, `WEATHER_API_KEY`, Database URL).
4. Run the database init script: `npm run db:init`
5. Start the server: `npm start`

#### Frontend Setup (`skysense_ai`)
1. Navigate to the mobile folder: `cd skysense_ai`
2. Get packages: `flutter pub get`
3. Run the app: `flutter run`
