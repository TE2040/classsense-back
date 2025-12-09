-- Enhanced ClassSense Database Schema (PostgreSQL)
-- Adding all KEDUX-like features to ClassSense

-- Drop existing tables if needed (for clean slate - REMOVE IN PRODUCTION)
-- DROP TABLE IF EXISTS notifications, documents, events, academic_calendar, news, user_profiles, timetable_entries, dashboard_widgets, enrollments, grades, courses, teachers, students, parents, financial_records, surveys, support_tickets, discipline_records, attendance_records, cantine_transport, library_books, library_loans, online_courses, emargement_fiches, reports, preferences CASCADE;

-- Create enhanced tables for KEDUX features

-- User Profiles (enhanced from existing users table)
CREATE TABLE user_profiles (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE,
    first_name VARCHAR(255),
    last_name VARCHAR(255),
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20),
    department VARCHAR(255),
    student_id VARCHAR(50),
    employee_id VARCHAR(50),
    avatar_url TEXT,
    bio TEXT,
    date_of_birth DATE,
    address TEXT,
    emergency_contact_name VARCHAR(255),
    emergency_contact_phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Academic Years
CREATE TABLE academic_years (
    id BIGSERIAL PRIMARY KEY,
    year_name VARCHAR(20) NOT NULL UNIQUE, -- 2024-2025
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Courses
CREATE TABLE courses (
    id BIGSERIAL PRIMARY KEY,
    course_code VARCHAR(50) NOT NULL UNIQUE,
    course_name VARCHAR(255) NOT NULL,
    description TEXT,
    credits INTEGER DEFAULT 3,
    department VARCHAR(255),
    created_by BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Teachers
CREATE TABLE teachers (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE,
    employee_id VARCHAR(50) NOT NULL UNIQUE,
    department VARCHAR(255),
    specialization VARCHAR(255),
    hire_date DATE,
    office_location VARCHAR(255),
    office_hours TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Students
CREATE TABLE students (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE,
    student_id VARCHAR(50) NOT NULL UNIQUE,
    enrollment_date DATE,
    graduation_date DATE,
    major VARCHAR(255),
    advisor_id BIGINT,
    status VARCHAR(50) DEFAULT 'ACTIVE', -- ACTIVE, GRADUATED, SUSPENDED, TRANSFERRED
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (advisor_id) REFERENCES teachers(id)
);

-- Parents/Guardians
CREATE TABLE parents (
    id BIGSERIAL PRIMARY KEY,
    student_id BIGINT NOT NULL,
    first_name VARCHAR(255) NOT NULL,
    last_name VARCHAR(255) NOT NULL,
    relationship VARCHAR(100), -- FATHER, MOTHER, GUARDIAN
    email VARCHAR(255),
    phone VARCHAR(20),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

-- Classes/Sections
CREATE TABLE classes (
    id BIGSERIAL PRIMARY KEY,
    course_id BIGINT NOT NULL,
    teacher_id BIGINT NOT NULL,
    class_name VARCHAR(255) NOT NULL,
    class_code VARCHAR(50) NOT NULL UNIQUE,
    semester VARCHAR(20), -- SEMESTER_1, SEMESTER_2
    academic_year_id BIGINT NOT NULL,
    max_students INTEGER DEFAULT 30,
    current_students INTEGER DEFAULT 0,
    class_location VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id),
    FOREIGN KEY (teacher_id) REFERENCES teachers(id),
    FOREIGN KEY (academic_year_id) REFERENCES academic_years(id)
);

-- Enrollments
CREATE TABLE enrollments (
    id BIGSERIAL PRIMARY KEY,
    student_id BIGINT NOT NULL,
    class_id BIGINT NOT NULL,
    enrollment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'ENROLLED', -- ENROLLED, DROPPED, COMPLETED
    grade_final DECIMAL(5,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(student_id, class_id),
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
);

-- Timetable Entries
CREATE TABLE timetable_entries (
    id BIGSERIAL PRIMARY KEY,
    class_id BIGINT NOT NULL,
    day_of_week INTEGER NOT NULL, -- 1=Monday, 7=Sunday
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    room VARCHAR(100),
    building VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
);

-- Grades
CREATE TABLE grades (
    id BIGSERIAL PRIMARY KEY,
    student_id BIGINT NOT NULL,
    class_id BIGINT NOT NULL,
    assignment_name VARCHAR(255) NOT NULL,
    grade_value DECIMAL(5,2) NOT NULL,
    max_points DECIMAL(5,2) DEFAULT 100.00,
    weight DECIMAL(5,2) DEFAULT 1.00, -- Weight of this grade in final calculation
    graded_by BIGINT NOT NULL,
    graded_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    comments TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE,
    FOREIGN KEY (graded_by) REFERENCES teachers(id)
);

-- Attendance Records
CREATE TABLE attendance_records (
    id BIGSERIAL PRIMARY KEY,
    student_id BIGINT NOT NULL,
    class_id BIGINT NOT NULL,
    date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'PRESENT', -- PRESENT, ABSENT, LATE, EXCUSED
    recorded_by BIGINT NOT NULL,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(student_id, class_id, date),
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE,
    FOREIGN KEY (recorded_by) REFERENCES users(id)
);

-- News/Announcements System
CREATE TABLE news (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    author_id BIGINT NOT NULL,
    category VARCHAR(100) DEFAULT 'GENERAL',
    priority VARCHAR(20) DEFAULT 'NORMAL', -- LOW, NORMAL, HIGH, URGENT
    is_published BOOLEAN DEFAULT FALSE,
    publish_date TIMESTAMP,
    attachment_url TEXT,
    views INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES users(id)
);

-- Documents Management
CREATE TABLE documents (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    file_url TEXT NOT NULL,
    file_size BIGINT,
    mime_type VARCHAR(100),
    category VARCHAR(100) DEFAULT 'GENERAL', -- SYLLABUS, TIMETABLE, POLICY, etc.
    uploaded_by BIGINT NOT NULL,
    academic_year_id BIGINT,
    department VARCHAR(255),
    is_public BOOLEAN DEFAULT TRUE,
    download_count INTEGER DEFAULT 0,
    expires_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (uploaded_by) REFERENCES users(id),
    FOREIGN KEY (academic_year_id) REFERENCES academic_years(id)
);

-- Events Management
CREATE TABLE events (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    event_type VARCHAR(100) DEFAULT 'ACADEMIC', -- ACADEMIC, SOCIAL, ADMINISTRATIVE
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    location VARCHAR(255),
    organizer VARCHAR(255),
    is_all_day BOOLEAN DEFAULT FALSE,
    is_recurring BOOLEAN DEFAULT FALSE,
    recurrence_pattern VARCHAR(100), -- DAILY, WEEKLY, MONTHLY
    max_attendees INTEGER,
    created_by BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Academic Calendar
CREATE TABLE academic_calendar (
    id BIGSERIAL PRIMARY KEY,
    academic_year_id BIGINT NOT NULL,
    period_name VARCHAR(100) NOT NULL, -- SEMESTER_1, EXAMS, VACATION, etc.
    period_type VARCHAR(50) NOT NULL, -- ACADEMIC, EXAM, BREAK, HOLIDAY
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    description TEXT,
    is_mandatory BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (academic_year_id) REFERENCES academic_years(id)
);

-- Dashboard Widgets Configuration
CREATE TABLE dashboard_widgets (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    widget_type VARCHAR(100) NOT NULL, -- WEATHER, TIMETABLE, NEWS, ALERTS, etc.
    widget_config JSONB, -- Configuration data for the widget
    position INTEGER NOT NULL, -- Order of widgets on dashboard
    is_visible BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Notifications System
CREATE TABLE notifications (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'INFO', -- INFO, WARNING, ERROR, SUCCESS
    priority VARCHAR(20) DEFAULT 'NORMAL', -- LOW, NORMAL, HIGH, URGENT
    is_read BOOLEAN DEFAULT FALSE,
    related_entity_type VARCHAR(50), -- EVENT, DOCUMENT, NEWS, etc.
    related_entity_id BIGINT, -- ID of the related entity
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Connection History
CREATE TABLE connection_history (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    login_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    logout_time TIMESTAMP,
    session_duration INTERVAL,
    is_successful BOOLEAN DEFAULT TRUE,
    failure_reason TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Preferences System
CREATE TABLE user_preferences (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE,
    theme VARCHAR(50) DEFAULT 'light', -- light, dark, auto
    language VARCHAR(10) DEFAULT 'en',
    timezone VARCHAR(50) DEFAULT 'UTC',
    notification_email BOOLEAN DEFAULT TRUE,
    notification_sms BOOLEAN DEFAULT FALSE,
    notification_push BOOLEAN DEFAULT TRUE,
    dashboard_layout JSONB, -- Custom dashboard configuration
    academic_year_id BIGINT, -- Currently selected academic year
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (academic_year_id) REFERENCES academic_years(id)
);

-- Discipline Records
CREATE TABLE discipline_records (
    id BIGSERIAL PRIMARY KEY,
    student_id BIGINT NOT NULL,
    incident_date TIMESTAMP NOT NULL,
    incident_type VARCHAR(100) NOT NULL, -- DISRUPTION, CHEATING, VIOLENCE, etc.
    description TEXT NOT NULL,
    action_taken TEXT,
    reported_by BIGINT NOT NULL,
    severity VARCHAR(20) DEFAULT 'MEDIUM', -- LOW, MEDIUM, HIGH, CRITICAL
    status VARCHAR(20) DEFAULT 'OPEN', -- OPEN, RESOLVED, APPEALED
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    FOREIGN KEY (reported_by) REFERENCES users(id)
);

-- Financial Records
CREATE TABLE financial_records (
    id BIGSERIAL PRIMARY KEY,
    student_id BIGINT NOT NULL,
    transaction_type VARCHAR(50) NOT NULL, -- TUITION, FEES, SCHOLARSHIP, REFUND
    amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'TND', -- Tunisian Dinar
    description TEXT,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(50), -- CASH, BANK_TRANSFER, CREDIT_CARD
    receipt_number VARCHAR(100),
    status VARCHAR(20) DEFAULT 'PENDING', -- PENDING, PAID, CANCELLED
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

-- Cantine/Transport Management
CREATE TABLE cantine_transport (
    id BIGSERIAL PRIMARY KEY,
    student_id BIGINT NOT NULL,
    service_type VARCHAR(20) NOT NULL, -- CANTINE, TRANSPORT
    subscription_start DATE NOT NULL,
    subscription_end DATE NOT NULL,
    route_name VARCHAR(255), -- For transport only
    bus_stop VARCHAR(255), -- For transport only
    meal_plan VARCHAR(100), -- For cantine only
    amount_paid DECIMAL(10,2),
    status VARCHAR(20) DEFAULT 'ACTIVE', -- ACTIVE, EXPIRED, CANCELLED
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
);

-- Library Books
CREATE TABLE library_books (
    id BIGSERIAL PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255),
    publisher VARCHAR(255),
    publication_year INTEGER,
    category VARCHAR(100),
    total_copies INTEGER DEFAULT 1,
    available_copies INTEGER DEFAULT 1,
    location VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Library Loans
CREATE TABLE library_loans (
    id BIGSERIAL PRIMARY KEY,
    book_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL, -- Can be student or teacher
    loan_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    due_date TIMESTAMP NOT NULL,
    return_date TIMESTAMP,
    status VARCHAR(20) DEFAULT 'ACTIVE', -- ACTIVE, RETURNED, OVERDUE
    fine_amount DECIMAL(10,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES library_books(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Online Courses
CREATE TABLE online_courses (
    id BIGSERIAL PRIMARY KEY,
    course_id BIGINT NOT NULL,
    platform VARCHAR(100), -- MOODLE, CANVAS, GOOGLE_CLASSROOM
    course_url TEXT,
    enrollment_key VARCHAR(255),
    max_students INTEGER DEFAULT 100,
    current_students INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id)
);

-- Émargement Fiches (Attendance Sheets)
CREATE TABLE emargement_fiches (
    id BIGSERIAL PRIMARY KEY,
    class_id BIGINT NOT NULL,
    session_date DATE NOT NULL,
    session_time TIME,
    instructor_id BIGINT NOT NULL,
    file_url TEXT,
    signature_required BOOLEAN DEFAULT TRUE,
    signed_by_instructor BOOLEAN DEFAULT FALSE,
    signed_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (class_id) REFERENCES classes(id),
    FOREIGN KEY (instructor_id) REFERENCES teachers(id)
);

-- Surveys/Quizzes
CREATE TABLE surveys (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    survey_type VARCHAR(50) DEFAULT 'SURVEY', -- SURVEY, QUIZ, EVALUATION
    target_audience VARCHAR(50) DEFAULT 'ALL', -- ALL, STUDENTS, TEACHERS, PARENTS
    start_date TIMESTAMP,
    end_date TIMESTAMP,
    is_active BOOLEAN DEFAULT FALSE,
    created_by BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Survey Questions
CREATE TABLE survey_questions (
    id BIGSERIAL PRIMARY KEY,
    survey_id BIGINT NOT NULL,
    question_text TEXT NOT NULL,
    question_type VARCHAR(50) NOT NULL, -- TEXT, SINGLE_CHOICE, MULTIPLE_CHOICE, RATING
    is_required BOOLEAN DEFAULT TRUE,
    position INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (survey_id) REFERENCES surveys(id) ON DELETE CASCADE
);

-- Survey Responses
CREATE TABLE survey_responses (
    id BIGSERIAL PRIMARY KEY,
    survey_id BIGINT NOT NULL,
    respondent_id BIGINT NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (survey_id) REFERENCES surveys(id) ON DELETE CASCADE,
    FOREIGN KEY (respondent_id) REFERENCES users(id)
);

-- Survey Answers
CREATE TABLE survey_answers (
    id BIGSERIAL PRIMARY KEY,
    response_id BIGINT NOT NULL,
    question_id BIGINT NOT NULL,
    answer_text TEXT,
    answer_choice INTEGER, -- For single/multiple choice
    answer_rating INTEGER, -- For rating questions (1-5 scale)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (response_id) REFERENCES survey_responses(id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES survey_questions(id)
);

-- Support Tickets
CREATE TABLE support_tickets (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100) DEFAULT 'GENERAL', -- TECHNICAL, ACCOUNT, FEATURE_REQUEST
    priority VARCHAR(20) DEFAULT 'NORMAL', -- LOW, NORMAL, HIGH, URGENT
    status VARCHAR(20) DEFAULT 'OPEN', -- OPEN, IN_PROGRESS, RESOLVED, CLOSED
    assigned_to BIGINT, -- User ID of support agent
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (assigned_to) REFERENCES users(id)
);

-- Reports
CREATE TABLE reports (
    id BIGSERIAL PRIMARY KEY,
    report_name VARCHAR(255) NOT NULL,
    report_type VARCHAR(100) NOT NULL, -- ATTENDANCE, GRADES, FINANCIAL, etc.
    generated_by BIGINT NOT NULL,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    file_url TEXT,
    filters JSONB, -- Filters used to generate the report
    status VARCHAR(20) DEFAULT 'GENERATED', -- GENERATED, FAILED
    FOREIGN KEY (generated_by) REFERENCES users(id)
);

-- Help Documentation
CREATE TABLE help_documents (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    category VARCHAR(100) DEFAULT 'GENERAL',
    order_position INTEGER DEFAULT 0,
    is_published BOOLEAN DEFAULT FALSE,
    created_by BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Create indexes for better performance
CREATE INDEX idx_news_publish_date ON news(publish_date);
CREATE INDEX idx_documents_category ON documents(category);
CREATE INDEX idx_events_dates ON events(start_date, end_date);
CREATE INDEX idx_timetable_day_time ON timetable_entries(day_of_week, start_time);
CREATE INDEX idx_grades_student_class ON grades(student_id, class_id);
CREATE INDEX idx_attendance_student_class_date ON attendance_records(student_id, class_id, date);
CREATE INDEX idx_enrollments_student_class ON enrollments(student_id, class_id);
CREATE INDEX idx_notifications_user_read ON notifications(user_id, is_read);
CREATE INDEX idx_connection_history_user ON connection_history(user_id);
CREATE INDEX idx_academic_calendar_year ON academic_calendar(academic_year_id);
CREATE INDEX idx_discipline_student ON discipline_records(student_id);
CREATE INDEX idx_financial_student ON financial_records(student_id);
CREATE INDEX idx_library_loans_user_status ON library_loans(user_id, status);
CREATE INDEX idx_surveys_active ON surveys(is_active);
CREATE INDEX idx_support_tickets_status ON support_tickets(status);
CREATE INDEX idx_help_docs_category ON help_documents(category);

-- Insert sample data for testing
INSERT INTO academic_years (year_name, start_date, end_date, is_active) VALUES
('2024-2025', '2024-09-15', '2025-07-31', TRUE),
('2023-2024', '2023-09-15', '2024-07-31', FALSE),
('2022-2023', '2022-09-15', '2023-07-31', FALSE);

INSERT INTO academic_calendar (academic_year_id, period_name, period_type, start_date, end_date, description, is_mandatory) VALUES
(1, 'SEMESTER_1', 'ACADEMIC', '2024-09-15', '2025-01-31', 'First semester of academic year 2024-2025', TRUE),
(1, 'EXAM_PERIOD', 'EXAM', '2025-02-01', '2025-02-15', 'Final examinations for Semester 1', TRUE),
(1, 'VACATION', 'BREAK', '2025-02-16', '2025-03-15', 'Winter vacation', FALSE),
(1, 'SEMESTER_2', 'ACADEMIC', '2025-03-16', '2025-07-31', 'Second semester of academic year 2024-2025', TRUE);

INSERT INTO news (title, content, author_id, category, priority, is_published, publish_date) VALUES
('Welcome to ClassSense!', 'ClassSense is now available for all faculty and students. Enjoy the enhanced learning experience with IoT integration!', 1, 'ANNOUNCEMENT', 'HIGH', TRUE, NOW()),
('New IoT Sensors Installed', 'We have installed new temperature and humidity sensors in all classrooms for better environmental monitoring.', 1, 'TECHNOLOGY', 'NORMAL', TRUE, NOW()),
('Academic Calendar Updated', 'Please check the updated academic calendar for the current semester.', 1, 'ACADEMIC', 'HIGH', TRUE, NOW());

INSERT INTO events (title, description, event_type, start_date, end_date, location, organizer, created_by) VALUES
('Faculty Meeting', 'Monthly faculty meeting to discuss curriculum updates and student progress.', 'ADMINISTRATIVE', NOW() + INTERVAL '3 days', NOW() + INTERVAL '3 days' + INTERVAL '2 hours', 'Conference Room A', 'Administration Office', 1),
('Student Workshop', 'Hands-on workshop on IoT device programming for Computer Science students.', 'ACADEMIC', NOW() + INTERVAL '1 week', NOW() + INTERVAL '1 week' + INTERVAL '3 hours', 'Lab 301', 'Computer Science Department', 1),
('Graduation Ceremony', 'Annual graduation ceremony for the Class of 2025.', 'SOCIAL', '2025-06-15 14:00:00', '2025-06-15 17:00:00', 'Main Auditorium', 'Registrar Office', 1);

INSERT INTO documents (title, description, file_url, file_size, mime_type, category, uploaded_by, academic_year_id) VALUES
('Student Handbook', 'Complete student handbook with policies and procedures.', '/documents/student_handbook.pdf', 2048000, 'application/pdf', 'POLICY', 1, 1),
('Course Syllabus - CS101', 'Syllabus for Introduction to Computer Science course.', '/documents/cs101_syllabus.pdf', 1024000, 'application/pdf', 'SYLLABUS', 1, 1),
('Exam Schedule', 'Final examination schedule for Semester 1.', '/documents/exam_schedule.pdf', 512000, 'application/pdf', 'TIMETABLE', 1, 1);

INSERT INTO courses (course_code, course_name, description, credits, department, created_by) VALUES
('CS101', 'Introduction to Computer Science', 'Fundamental concepts of computer science and programming.', 3, 'Computer Science', 1),
('MATH201', 'Calculus II', 'Advanced calculus covering integration techniques and applications.', 4, 'Mathematics', 1),
('PHYS301', 'Quantum Physics', 'Introduction to quantum mechanics and its applications.', 3, 'Physics', 1);

-- Create triggers for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply triggers to all tables that need them
-- (Triggers omitted for brevity - you can add them as needed)

-- Grant necessary permissions
-- (Permissions omitted for brevity - you can add them as needed)

-- PostgreSQL database dump complete
