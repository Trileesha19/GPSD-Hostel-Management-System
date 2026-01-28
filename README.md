# Hostel Management System

A comprehensive hostel management system built with Next.js frontend and Express.js backend, using Supabase for authentication and database management.

## Project Structure

```
hostel-management-system/
├── frontend/                 # Next.js React application
│   ├── src/
│   │   ├── app/             # Next.js app router pages
│   │   ├── components/      # React components
│   │   ├── contexts/        # React contexts
│   │   ├── hooks/           # Custom hooks
│   │   └── lib/             # Utility functions
│   ├── public/              # Static assets
│   ├── package.json
│   └── README.md
├── backend/                 # Express.js API server
│   ├── supabase-schema.sql  # Database schema
│   ├── index.js            # Main server file
│   ├── package.json
│   └── README.md
└── README.md               # This file
```

## Quick Start

### Frontend Setup

1. Navigate to frontend directory:
```bash
cd frontend
```

2. Install dependencies:
```bash
npm install
```

3. Create `.env.local` file with Supabase credentials

4. Run development server:
```bash
npm run dev
```

### Backend Setup

1. Navigate to backend directory:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Create `.env` file with Supabase credentials

4. Run development server:
```bash
npm run dev
```

## Features

- **Multi-role Authentication**: Student, Admin, Warden, Accountant, Maintenance Staff, Visitor
- **Student Management**: Applications, room assignments, payments
- **Room Management**: Availability, maintenance, assignments
- **Payment System**: Fee tracking, payment history
- **Complaint System**: Issue reporting and tracking
- **Notification System**: Real-time updates
- **Reports & Analytics**: Comprehensive reporting

## Tech Stack

### Frontend
- Next.js 15
- React 18
- TypeScript
- Tailwind CSS
- Supabase Auth
- Recharts

### Backend
- Express.js
- Supabase (PostgreSQL)
- Node.js
- CORS enabled

## Database

The database schema is defined in `backend/supabase-schema.sql`. Import this into your Supabase project.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License