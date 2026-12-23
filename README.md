# FarmSetu 🌱
### AI-Powered Smart Farming Platform

FarmSetu is an AI-powered smart farming platform designed to help farmers make informed agricultural decisions, access digital farming resources, manage agricultural products, and connect with buyers.

The platform combines a Flutter-based Farmer Application, a React-based Admin Dashboard, and a Python FastAPI backend.

**GitHub Repository:** https://github.com/Jitesh7756/FarmSetu

---

## 1. Project Overview

FarmSetu aims to bridge the gap between farmers and smarter agricultural technology through a unified digital platform.

It provides farming guidance, AI-assisted plant disease identification, weather information, agricultural product management, and marketplace functionality.

## 2. Main Modules

### Farmer Application
Built using Flutter.

Features include:
- Farmer registration and login.
- Secure authentication using JWT.
- Farmer profile management.
- Crop Guide.
- AI-based Plant Disease Detection.
- Crop Care guidance.
- Seasonal Farming information.
- Pest Management guidance.
- Fertilizer information.
- Weather information.
- AI Farming Assistant.
- Agricultural Marketplace.
- Product availability management.

### Admin Dashboard
Built using React and Vite.

Features include:
- Administrator authentication.
- Dashboard overview and analytics.
- Farmer and product management.
- Marketplace and order management.
- Content management.
- Administrative API integration.

### Backend
Built using Python FastAPI.

Features include:
- REST API architecture.
- Farmer registration and authentication.
- JWT-based authorization.
- Farmer profile APIs.
- Marketplace and product management.
- Order management.
- Administrative APIs.
- AI disease detection endpoint.
- SQLite database support.
- Optional PostgreSQL database configuration.

## 3. Technology Stack

| Component | Technologies |
|---|---|
| Farmer Application | Flutter, Dart |
| Admin Dashboard | React, JavaScript, Vite |
| Backend | Python, FastAPI |
| Database | SQLite, PostgreSQL support |
| Authentication | JWT |
| AI Model | ONNX Runtime |
| API Testing | Swagger UI |
| Version Control | Git and GitHub |

## 4. Project Structure

```text
FarmSetu/
│
├── backend/
│   ├── main.py
│   ├── admin_routes.py
│   ├── database.py
│   ├── disease_model.py
│   ├── assistant_knowledge.py
│   ├── models/
│   │   ├── config.json
│   │   └── plant_disease_model.onnx
│   ├── requirements.txt
│   └── .gitignore
│
├── farmer_app/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── screens/
│   │   └── services/
│   ├── android/
│   ├── web/
│   ├── pubspec.yaml
│   └── .gitignore
│
├── admin_dashboard/
│   ├── src/
│   ├── public/
│   ├── package.json
│   └── .gitignore
│
├── .gitignore
├── README.md
└── LICENSE
```

## 5. Installation and Setup

### Prerequisites

Install the following software:

- Python
- Flutter SDK
- Dart SDK (included with Flutter)
- Node.js and npm
- Git
- Visual Studio Code

### A. Backend Setup

Open a terminal:

```bash
cd backend
python -m venv .venv
```

Activate the environment on Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Create a local `.env` file using the configuration required by the backend. Configure your database and authentication settings. Never publish real credentials.

Start the backend:

```bash
python -m uvicorn main:app --reload
```

Backend API:

`http://127.0.0.1:8000`

Swagger API documentation:

`http://127.0.0.1:8000/docs`

### B. Farmer Application Setup

Open another terminal:

```bash
cd farmer_app
flutter pub get
flutter run -d chrome
```

The Farmer Application will open in Chrome.

### C. Admin Dashboard Setup

Open another terminal:

```bash
cd admin_dashboard
npm install
npm run dev
```

The Admin Dashboard will be available at:

`http://localhost:5173`

**Note:** Run the backend before starting the applications. Local API URLs and configuration may need adjustment when deploying to a hosted environment.

## 6. AI-Based Plant Disease Detection

FarmSetu includes an ONNX-based image classification model for plant disease detection.

The Farmer Application allows users to submit plant images for AI-assisted analysis.

The backend processes the uploaded image and returns:
- Predicted disease or class.
- Confidence score.
- Alternative predictions.
- Model and uncertainty information.

**Important limitation:** Model predictions are experimental and should not be treated as a confirmed agricultural diagnosis. Accuracy may vary depending on plant species, image quality, lighting, and disease similarity. Farmers should seek expert advice before taking treatment decisions.

## 7. Security and Data Protection

- JWT-based authentication.
- Protected farmer and administrator APIs.
- Environment-based secret configuration.
- Git ignore rules for credentials and local databases.
- Uploaded files and generated build folders excluded from version control.

Never upload `.env` files, database files containing personal information, access tokens, or private credentials.

## 8. Current Project Status

The main application modules have been implemented and tested locally.

Completed work includes:
- Backend API development.
- Farmer authentication and profile management.
- Farmer Application.
- Admin Dashboard.
- Marketplace and order integration.
- AI-assisted disease detection.
- Local application build verification.
- Integration testing.
- GitHub source-code publication.

Further improvements and deployment preparation remain part of the project roadmap.

## 9. Future Enhancements

Planned enhancements include:

1. **Public Buyer Website:** A responsive website allowing buyers to browse agricultural products and connect with farmers without installing the Farmer Application.
2. **Interactive Admin Dashboard:** Making dashboard statistic cards clickable and linking them to relevant management sections.
3. **Application-wide Multilingual Support:** Extending English, Hindi, Marathi, Tamil, Telugu, and Gujarati language selection throughout all Farmer Application screens.
4. **Deployment:** Preparing the backend and frontend applications for accessible hosted environments.

## 10. Project Objective

The objective of FarmSetu is to make useful agricultural information and digital tools more accessible to farmers, improve access to agricultural marketplaces, and demonstrate how AI and modern software technologies can support smarter farming decisions.

---

**FarmSetu — Bridging Farmers with Smarter Decisions.** 🌾
