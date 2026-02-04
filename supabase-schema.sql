-- Hostel Management System Database Schema
-- This file contains all the SQL commands to set up the database schema for Supabase

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create custom types
CREATE TYPE user_role AS ENUM (
    'student',
    'admin',
    'warden',
    'accountant',
    'maintenance_staff',
    'visitor'
);

CREATE TYPE application_type AS ENUM (
    'new',
    'renewal'
);

CREATE TYPE application_status AS ENUM (
    'pending',
    'approved',
    'rejected',
    'under_review'
);

CREATE TYPE payment_status AS ENUM (
    'pending',
    'completed',
    'failed',
    'refunded'
);

CREATE TYPE complaint_status AS ENUM (
    'pending',
    'in_progress',
    'completed',
    'cancelled'
);

CREATE TYPE room_status AS ENUM (
    'available',
    'occupied',
    'maintenance',
    'reserved'
);

CREATE TYPE student_status AS ENUM (
    'active',
    'inactive',
    'suspended',
    'graduated'
);

CREATE TYPE visit_status AS ENUM (
    'pending',
    'approved',
    'rejected',
    'completed'
);

-- Users table (extends Supabase auth.users)
CREATE TABLE public.users (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    role user_role NOT NULL DEFAULT 'student',
    phone VARCHAR(20),
    address TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Hostels table
CREATE TABLE public.hostels (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    address TEXT NOT NULL,
    total_rooms INTEGER NOT NULL DEFAULT 0,
    total_capacity INTEGER NOT NULL DEFAULT 0,
    warden_id UUID REFERENCES public.users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Rooms table
CREATE TABLE public.rooms (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    hostel_id UUID REFERENCES public.hostels(id) ON DELETE CASCADE NOT NULL,
    room_number VARCHAR(10) NOT NULL,
    floor INTEGER NOT NULL,
    capacity INTEGER NOT NULL DEFAULT 1,
    current_occupancy INTEGER DEFAULT 0,
    status room_status DEFAULT 'available',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(hostel_id, room_number)
);

-- Students table
CREATE TABLE public.students (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
    student_id VARCHAR(20) UNIQUE NOT NULL,
    hostel_id UUID REFERENCES public.hostels(id),
    room_id UUID REFERENCES public.rooms(id),
    status student_status DEFAULT 'active',
    admission_date DATE,
    course VARCHAR(100),
    year_of_study INTEGER,
    emergency_contact VARCHAR(20),
    parent_name VARCHAR(255),
    parent_phone VARCHAR(20),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Applications table
CREATE TABLE public.applications (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    student_id UUID REFERENCES public.students(id) ON DELETE CASCADE NOT NULL,
    type application_type NOT NULL,
    status application_status DEFAULT 'pending',
    hostel_id UUID REFERENCES public.hostels(id),
    preferred_room_type VARCHAR(50),
    reason TEXT,
    documents JSONB,
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    reviewed_at TIMESTAMP WITH TIME ZONE,
    reviewed_by UUID REFERENCES public.users(id),
    comments TEXT
);

-- Payments table
CREATE TABLE public.payments (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    student_id UUID REFERENCES public.students(id) ON DELETE CASCADE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_type VARCHAR(50) NOT NULL, -- 'hostel_fee', 'security_deposit', 'penalty', etc.
    status payment_status DEFAULT 'pending',
    payment_method VARCHAR(50), -- 'online', 'offline', 'cash', 'cheque'
    transaction_id VARCHAR(100),
    receipt_url TEXT,
    due_date DATE,
    paid_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Complaints table
CREATE TABLE public.complaints (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    student_id UUID REFERENCES public.students(id) ON DELETE CASCADE NOT NULL,
    type VARCHAR(100) NOT NULL, -- 'maintenance', 'discipline', 'facility', 'other'
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    status complaint_status DEFAULT 'pending',
    priority VARCHAR(20) DEFAULT 'medium', -- 'low', 'medium', 'high', 'urgent'
    assigned_to UUID REFERENCES public.users(id),
    room_id UUID REFERENCES public.rooms(id),
    images JSONB, -- Array of image URLs
    resolution_notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    resolved_at TIMESTAMP WITH TIME ZONE
);

-- Notifications table
CREATE TABLE public.notifications (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) NOT NULL, -- 'payment_due', 'approval', 'notice', 'complaint_update'
    read_status BOOLEAN DEFAULT FALSE,
    data JSONB, -- Additional data for the notification
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    read_at TIMESTAMP WITH TIME ZONE
);

-- Visits table
CREATE TABLE public.visits (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    visitor_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
    student_id UUID REFERENCES public.students(id) ON DELETE CASCADE NOT NULL,
    visitor_name VARCHAR(255) NOT NULL,
    visitor_phone VARCHAR(20) NOT NULL,
    relationship VARCHAR(50) NOT NULL,
    visit_date DATE NOT NULL,
    visit_time TIME NOT NULL,
    purpose TEXT,
    status visit_status DEFAULT 'pending',
    approved_by UUID REFERENCES public.users(id),
    approved_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Leave applications table
CREATE TABLE public.leave_applications (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    student_id UUID REFERENCES public.students(id) ON DELETE CASCADE NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    reason TEXT NOT NULL,
    status application_status DEFAULT 'pending',
    approved_by UUID REFERENCES public.users(id),
    approved_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Room change requests table
CREATE TABLE public.room_change_requests (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    student_id UUID REFERENCES public.students(id) ON DELETE CASCADE NOT NULL,
    current_room_id UUID REFERENCES public.rooms(id) NOT NULL,
    requested_room_id UUID REFERENCES public.rooms(id) NOT NULL,
    reason TEXT NOT NULL,
    status application_status DEFAULT 'pending',
    approved_by UUID REFERENCES public.users(id),
    approved_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- System logs table
CREATE TABLE public.logs (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.users(id),
    action VARCHAR(100) NOT NULL,
    table_name VARCHAR(50),
    record_id UUID,
    old_values JSONB,
    new_values JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Hostel policies table
CREATE TABLE public.hostel_policies (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    hostel_id UUID REFERENCES public.hostels(id) ON DELETE CASCADE NOT NULL,
    policy_type VARCHAR(100) NOT NULL, -- 'fee_structure', 'rules', 'timings', 'penalties'
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_by UUID REFERENCES public.users(id) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX idx_users_role ON public.users(role);
CREATE INDEX idx_students_user_id ON public.students(user_id);
CREATE INDEX idx_students_hostel_id ON public.students(hostel_id);
CREATE INDEX idx_students_room_id ON public.students(room_id);
CREATE INDEX idx_applications_student_id ON public.applications(student_id);
CREATE INDEX idx_applications_status ON public.applications(status);
CREATE INDEX idx_payments_student_id ON public.payments(student_id);
CREATE INDEX idx_payments_status ON public.payments(status);
CREATE INDEX idx_complaints_student_id ON public.complaints(student_id);
CREATE INDEX idx_complaints_status ON public.complaints(status);
CREATE INDEX idx_complaints_assigned_to ON public.complaints(assigned_to);
CREATE INDEX idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX idx_notifications_read_status ON public.notifications(read_status);
CREATE INDEX idx_visits_student_id ON public.visits(student_id);
CREATE INDEX idx_visits_visitor_id ON public.visits(visitor_id);
CREATE INDEX idx_visits_status ON public.visits(status);
CREATE INDEX idx_logs_user_id ON public.logs(user_id);
CREATE INDEX idx_logs_created_at ON public.logs(created_at);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add updated_at triggers
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_hostels_updated_at BEFORE UPDATE ON public.hostels FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_rooms_updated_at BEFORE UPDATE ON public.rooms FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_students_updated_at BEFORE UPDATE ON public.students FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON public.payments FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_complaints_updated_at BEFORE UPDATE ON public.complaints FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_visits_updated_at BEFORE UPDATE ON public.visits FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_leave_applications_updated_at BEFORE UPDATE ON public.leave_applications FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_room_change_requests_updated_at BEFORE UPDATE ON public.room_change_requests FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_hostel_policies_updated_at BEFORE UPDATE ON public.hostel_policies FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Row Level Security (RLS) policies
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hostels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.complaints ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.visits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leave_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.room_change_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hostel_policies ENABLE ROW LEVEL SECURITY;

-- Basic RLS policies (can be customized based on requirements)
-- Users can view their own data
CREATE POLICY "Users can view own data" ON public.users FOR SELECT USING (auth.uid() = id);

-- Students can view their own data
CREATE POLICY "Students can view own data" ON public.students FOR SELECT USING (auth.uid() = user_id);

-- Admins can view all data
CREATE POLICY "Admins can view all data" ON public.users FOR ALL USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role = 'admin'
    )
);

-- Insert sample data
INSERT INTO public.hostels (name, address, total_rooms, total_capacity) VALUES
('Boys Hostel A', '123 University Road, Campus', 50, 200),
('Girls Hostel B', '456 University Road, Campus', 40, 160),
('Boys Hostel C', '789 University Road, Campus', 60, 240);

-- Insert sample rooms for Boys Hostel A
INSERT INTO public.rooms (hostel_id, room_number, floor, capacity, status) 
SELECT 
    h.id,
    'A' || LPAD(room_num::text, 3, '0'),
    CASE 
        WHEN room_num <= 25 THEN 1
        ELSE 2
    END,
    CASE 
        WHEN room_num % 2 = 0 THEN 2
        ELSE 1
    END,
    'available'
FROM public.hostels h
CROSS JOIN generate_series(1, 50) AS room_num
WHERE h.name = 'Boys Hostel A';

-- Insert sample rooms for Girls Hostel B
INSERT INTO public.rooms (hostel_id, room_number, floor, capacity, status) 
SELECT 
    h.id,
    'B' || LPAD(room_num::text, 3, '0'),
    CASE 
        WHEN room_num <= 20 THEN 1
        ELSE 2
    END,
    CASE 
        WHEN room_num % 2 = 0 THEN 2
        ELSE 1
    END,
    'available'
FROM public.hostels h
CROSS JOIN generate_series(1, 40) AS room_num
WHERE h.name = 'Girls Hostel B';

-- Insert sample rooms for Boys Hostel C
INSERT INTO public.rooms (hostel_id, room_number, floor, capacity, status) 
SELECT 
    h.id,
    'C' || LPAD(room_num::text, 3, '0'),
    CASE 
        WHEN room_num <= 30 THEN 1
        ELSE 2
    END,
    CASE 
        WHEN room_num % 2 = 0 THEN 2
        ELSE 1
    END,
    'available'
FROM public.hostels h
CROSS JOIN generate_series(1, 60) AS room_num
WHERE h.name = 'Boys Hostel C';

-- Create announcements table
CREATE TABLE announcements (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    type VARCHAR(20) DEFAULT 'general' CHECK (type IN ('general', 'urgent', 'maintenance', 'event')),
    priority VARCHAR(10) DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high')),
    target_audience VARCHAR(20) DEFAULT 'all' CHECK (target_audience IN ('all', 'students', 'staff', 'specific_role')),
    target_role VARCHAR(50),
    created_by UUID REFERENCES users(id) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    expires_at TIMESTAMP WITH TIME ZONE,
    attachments TEXT[],
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create file_uploads table for tracking uploaded files
CREATE TABLE file_uploads (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES users(id) NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path TEXT NOT NULL,
    file_url TEXT NOT NULL,
    file_size BIGINT NOT NULL,
    file_type VARCHAR(100) NOT NULL,
    folder VARCHAR(100) DEFAULT 'general',
    uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for new tables
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.file_uploads ENABLE ROW LEVEL SECURITY;

-- RLS policies for announcements
CREATE POLICY "Users can view announcements" ON public.announcements FOR SELECT USING (
    is_active = true AND (
        target_audience = 'all' OR
        (target_audience = 'students' AND EXISTS (
            SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'student'
        )) OR
        (target_audience = 'staff' AND EXISTS (
            SELECT 1 FROM public.users WHERE id = auth.uid() AND role IN ('admin', 'warden', 'accountant', 'maintenance_staff')
        ))
    )
);

CREATE POLICY "Admins can manage announcements" ON public.announcements FOR ALL USING (
    EXISTS (
        SELECT 1 FROM public.users 
        WHERE id = auth.uid() AND role IN ('admin', 'warden')
    )
);

-- RLS policies for file_uploads
CREATE POLICY "Users can view own files" ON public.file_uploads FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own files" ON public.file_uploads FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own files" ON public.file_uploads FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own files" ON public.file_uploads FOR DELETE USING (auth.uid() = user_id);

-- RLS policies for notifications
CREATE POLICY "Users can view own notifications" ON public.notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own notifications" ON public.notifications FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "System can insert notifications" ON public.notifications FOR INSERT WITH CHECK (true);