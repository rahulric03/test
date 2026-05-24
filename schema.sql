-- Hospital Appointment System - Postgres Schema
-- Run this once before using the n8n workflow

CREATE TABLE IF NOT EXISTS patients (
    patient_id      SERIAL PRIMARY KEY,
    full_name       VARCHAR(200) NOT NULL,
    phone           VARCHAR(20) UNIQUE NOT NULL,
    date_of_birth   DATE,
    email           VARCHAR(200),
    allergies       TEXT,
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS doctors (
    doctor_id           SERIAL PRIMARY KEY,
    full_name           VARCHAR(200) NOT NULL,
    specialty           VARCHAR(100) NOT NULL,
    consultation_fee    NUMERIC(10, 2) DEFAULT 0,
    active              BOOLEAN DEFAULT true,
    created_at          TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS appointments (
    appointment_id      SERIAL PRIMARY KEY,
    patient_id          INT REFERENCES patients(patient_id),
    doctor_id           INT REFERENCES doctors(doctor_id),
    appointment_date    DATE NOT NULL,
    appointment_time    TIME NOT NULL,
    reason              TEXT,
    status              VARCHAR(20) DEFAULT 'confirmed',  -- confirmed | cancelled | completed
    created_at          TIMESTAMP DEFAULT NOW(),
    updated_at          TIMESTAMP,
    UNIQUE (doctor_id, appointment_date, appointment_time)
);

CREATE INDEX IF NOT EXISTS idx_patients_phone ON patients(phone);
CREATE INDEX IF NOT EXISTS idx_doctors_specialty ON doctors(specialty);
CREATE INDEX IF NOT EXISTS idx_appt_doctor_date ON appointments(doctor_id, appointment_date);

-- Sample seed data
INSERT INTO doctors (full_name, specialty, consultation_fee) VALUES
  ('Dr. Sarah Chen',     'Cardiology',       150.00),
  ('Dr. Raj Patel',      'General Medicine', 80.00),
  ('Dr. Maria Lopez',    'Pediatrics',       100.00),
  ('Dr. James Wilson',   'Orthopedics',      180.00),
  ('Dr. Aisha Khan',     'Dermatology',      120.00),
  ('Dr. David Kim',      'Neurology',        200.00),
  ('Dr. Priya Sharma',   'Gynecology',       130.00),
  ('Dr. Tom Nguyen',     'ENT',              110.00)
ON CONFLICT DO NOTHING;

INSERT INTO patients (full_name, phone, date_of_birth) VALUES
  ('John Doe',   '+15551234567', '1985-04-12'),
  ('Jane Smith', '+15559876543', '1992-11-30')
ON CONFLICT (phone) DO NOTHING;
