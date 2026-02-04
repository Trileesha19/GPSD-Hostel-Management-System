# Hostel Management System - Backend

This is the backend API for the Hostel Management System.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Create a `.env` file with the following variables:
```
SUPABASE_URL=your_supabase_url_here
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
PORT=5000
```

3. Run the development server:
```bash
npm run dev
```

## API Endpoints

- `GET /api/health` - Health check
- `GET /api/students` - Get all students
- `GET /api/rooms` - Get all rooms
- `GET /api/applications` - Get all applications
- `GET /api/payments` - Get all payments
- `GET /api/complaints` - Get all complaints

## Database

The database schema is defined in `supabase-schema.sql`. Make sure to run this in your Supabase SQL editor.
