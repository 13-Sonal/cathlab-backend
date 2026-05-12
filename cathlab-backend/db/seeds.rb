# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Cleaning existing data..."
HospitalUser.destroy_all
Otp.destroy_all
Video.destroy_all
Patient.destroy_all
User.destroy_all
Hospital.destroy_all

puts "Creating hospitals..."
hospital1 = Hospital.create!(
  name: "City General Hospital",
  code: "CGH001",
  address: "123 Medical Center Drive",
  city: "Mumbai",
  state: "Maharashtra",
  phone: "02212345678",
  email: "contact@cityhospital.com",
  active: true
)

hospital2 = Hospital.create!(
  name: "Metro Heart Institute",
  code: "MHI002",
  address: "456 Cardiac Avenue",
  city: "Delhi",
  state: "Delhi",
  phone: "01187654321",
  email: "info@metroheartinstitute.com",
  active: true
)

puts "Created #{Hospital.count} hospitals"

puts "Creating users..."
admin1 = User.create!(
  username: "admin",
  password: "password123",
  name: "Dr. Rajesh Kumar",
  email: "rajesh.kumar@cityhospital.com",
  phone: "9876543210",
  role: "administrator",
  active: true
)

doctor1 = User.create!(
  username: "doctor1",
  password: "password123",
  name: "Dr. Priya Sharma",
  email: "priya.sharma@cityhospital.com",
  phone: "9876543211",
  role: "doctor",
  active: true
)

admin2 = User.create!(
  username: "admin2",
  password: "password123",
  name: "Dr. Amit Patel",
  email: "amit.patel@metroheartinstitute.com",
  phone: "9876543212",
  role: "administrator",
  active: true
)

puts "Created #{User.count} users"

puts "Assigning users to hospitals..."
HospitalUser.create!(hospital: hospital1, user: admin1, active: true)
HospitalUser.create!(hospital: hospital1, user: doctor1, active: true)
HospitalUser.create!(hospital: hospital2, user: admin2, active: true)
# Admin1 has access to both hospitals
HospitalUser.create!(hospital: hospital2, user: admin1, active: true)

puts "Created #{HospitalUser.count} hospital-user associations"

puts "Creating sample patients..."
patient1 = Patient.create!(
  hospital: hospital1,
  patient_id: "UHID001",
  registration_no: "REG2024001",
  name: "Ramesh Gupta",
  phone: "9876543220",
  email: "ramesh.gupta@example.com",
  date_of_birth: Date.new(1965, 5, 15),
  gender: "Male"
)

patient2 = Patient.create!(
  hospital: hospital1,
  patient_id: "UHID002",
  registration_no: "REG2024002",
  name: "Sunita Mehta",
  phone: "9876543221",
  date_of_birth: Date.new(1972, 8, 22),
  gender: "Female"
)

patient3 = Patient.create!(
  hospital: hospital2,
  patient_id: "UHID003",
  registration_no: "REG2024003",
  name: "Arjun Singh",
  phone: "9876543222",
  date_of_birth: Date.new(1958, 12, 10),
  gender: "Male"
)

puts "Created #{Patient.count} patients"

puts "\n========================================="
puts "Seed data created successfully!"
puts "=========================================\n"
puts "\nLogin Credentials:"
puts "-" * 50
puts "Administrator 1 (Access to both hospitals):"
puts "  Username: admin"
puts "  Password: password123"
puts "  Hospitals: City General Hospital, Metro Heart Institute"
puts ""
puts "Doctor 1 (City General Hospital):"
puts "  Username: doctor1"
puts "  Password: password123"
puts "  Hospital: City General Hospital"
puts ""
puts "Administrator 2 (Metro Heart Institute):"
puts "  Username: admin2"
puts "  Password: password123"
puts "  Hospital: Metro Heart Institute"
puts "-" * 50
puts "\nSample Patients:"
puts "  - UHID001: Ramesh Gupta (City General Hospital)"
puts "  - UHID002: Sunita Mehta (City General Hospital)"
puts "  - UHID003: Arjun Singh (Metro Heart Institute)"
puts "-" * 50
puts "\nNote: Upload videos through the API to test the complete workflow"
puts "=========================================\n"
